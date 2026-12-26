use parking_lot::Mutex;
use rars::{Archive, ArchiveReader};
use std::cmp::Ordering;
use std::collections::HashMap;
use std::fs::File;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::Arc;

/// A file of an archive, by the path it has there.
#[derive(Debug, Clone)]
pub struct LocalRarFile {
    pub name: String,
    pub bytes: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct LocalRarMetadata {
    pub name: String,
    pub cover_image: Vec<u8>,
    pub path: String,
}

/// Orders names as a reader numbers pages: digit runs by value, so `2.jpg` precedes `10.jpg`.
fn natural_cmp(a: &str, b: &str) -> Ordering {
    let (la, lb) = (a.to_lowercase(), b.to_lowercase());
    let (mut x, mut y) = (la.chars().peekable(), lb.chars().peekable());
    loop {
        match (x.peek().copied(), y.peek().copied()) {
            (None, None) => return a.cmp(b),
            (None, _) => return Ordering::Less,
            (_, None) => return Ordering::Greater,
            (Some(p), Some(q)) if p.is_ascii_digit() && q.is_ascii_digit() => {
                let run = |it: &mut std::iter::Peekable<std::str::Chars>| {
                    let mut digits = String::new();
                    while let Some(c) = it.next_if(char::is_ascii_digit) {
                        digits.push(c);
                    }
                    digits
                };
                let (rx, ry) = (run(&mut x), run(&mut y));
                let (tx, ty) = (rx.trim_start_matches('0'), ry.trim_start_matches('0'));
                let order = tx
                    .len()
                    .cmp(&ty.len())
                    .then_with(|| tx.cmp(ty))
                    .then_with(|| rx.len().cmp(&ry.len()));
                if order != Ordering::Equal {
                    return order;
                }
            }
            (Some(p), Some(q)) => {
                if p != q {
                    return p.cmp(&q);
                }
                x.next();
                y.next();
            }
        }
    }
}

const PICTURES: [&str; 6] = ["jpg", "jpeg", "png", "webp", "gif", "avif"];

/// Named as one, though the reader may not know it by its name.
const MORE_PICTURES: [&str; 4] = ["jxl", "bmp", "heic", "heif"];

const SUBTITLES: [&str; 4] = ["srt", "ass", "ssa", "vtt"];

fn file_name(name: &str) -> &str {
    name.rsplit(['/', '\\']).next().unwrap_or(name)
}

fn extension(name: &str) -> String {
    file_name(name)
        .rsplit_once('.')
        .map(|(_, ending)| ending.to_lowercase())
        .unwrap_or_default()
}

/// Not the hidden copies ("._01.jpg") a Mac puts beside each file.
fn is_image_file(name: &str) -> bool {
    let ending = extension(name);
    !file_name(name).starts_with('.')
        && (PICTURES.contains(&ending.as_str()) || MORE_PICTURES.contains(&ending.as_str()))
}

fn is_subtitle_file(name: &str) -> bool {
    !file_name(name).starts_with('.') && SUBTITLES.contains(&extension(name).as_str())
}

/// The name begins with "cover": not "recovered_03.jpg" or "discover/01.png".
fn is_cover(name: &str) -> bool {
    file_name(name).to_lowercase().starts_with("cover")
}

/// The files `wanted` of an archive in reading order: the name to show and the
/// one the archive knows each by.
fn members(archive: &Archive, wanted: fn(&str) -> bool) -> Vec<(String, Vec<u8>)> {
    let mut found: Vec<(String, Vec<u8>)> = archive
        .members()
        .filter(|member| !member.meta.is_directory)
        .map(|member| {
            (
                String::from_utf8_lossy(&member.meta.name).to_string(),
                member.meta.name.clone(),
            )
        })
        .filter(|(name, _)| wanted(name))
        .collect();
    found.sort_by(|a, b| natural_cmp(&a.0, &b.0));
    found
}

fn open(archive_path: &str) -> Result<Archive, String> {
    let path = Path::new(archive_path);
    if !path.exists() {
        return Err(format!("File not found: {}", archive_path));
    }
    ArchiveReader::read_path(path)
        .map_err(|e| format!("Failed to read RAR archive {}: {}", archive_path, e))
}

/// The name and the cover of a CBR/RAR file: the picture called so, else the
/// first page.
pub fn extract_rar_metadata(archive_path: String) -> Result<LocalRarMetadata, String> {
    let archive = open(&archive_path)?;
    let pages = members(&archive, is_image_file);
    let (name, member) = pages
        .iter()
        .find(|(name, _)| is_cover(name))
        .or(pages.first())
        .ok_or_else(|| format!("No images found in RAR archive: {}", archive_path))?;
    let cover_image = archive
        .read_member(member, None)
        .map_err(|e| format!("Failed to extract cover image {}: {}", name, e))?
        .ok_or_else(|| format!("Cover image member {} not found in archive", name))?;
    Ok(LocalRarMetadata {
        name: Path::new(&archive_path)
            .file_stem()
            .and_then(|s| s.to_str())
            .unwrap_or("Unknown")
            .to_string(),
        cover_image,
        path: archive_path,
    })
}

/// Unpacks the pictures of a CBR/RAR file to `folder`, numbered in reading
/// order. Each goes straight to its file: a volume may be larger than what the
/// app may hold in memory.
pub fn extract_rar_pages(archive_path: String, folder: String) -> Result<(), String> {
    let archive = open(&archive_path)?;
    let files: HashMap<Vec<u8>, PathBuf> = members(&archive, is_image_file)
        .into_iter()
        .enumerate()
        .map(|(index, (name, member))| {
            let ending = extension(&name);
            let known = PICTURES.contains(&ending.as_str());
            let page = format!("{:03}.{}", index + 1, if known { &ending } else { "jpg" });
            (member, Path::new(&folder).join(page))
        })
        .collect();
    if files.is_empty() {
        return Err(format!("No images found in RAR archive: {}", archive_path));
    }
    archive
        .extract_to(None, |meta| {
            Ok(match files.get(&meta.name) {
                Some(file) => Box::new(File::create(file)?) as Box<dyn Write>,
                None => Box::new(std::io::sink()),
            })
        })
        .map_err(|e| format!("Failed to extract RAR archive {}: {}", archive_path, e))
}

/// A file read into memory.
struct Buffer(Arc<Mutex<Vec<u8>>>);

impl Write for Buffer {
    fn write(&mut self, bytes: &[u8]) -> std::io::Result<usize> {
        self.0.lock().extend_from_slice(bytes);
        Ok(bytes.len())
    }

    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}

/// The subtitle files of a RAR archive, by name.
pub fn extract_rar_subtitles(archive_path: String) -> Result<Vec<LocalRarFile>, String> {
    let archive = open(&archive_path)?;
    let files: Vec<_> = members(&archive, is_subtitle_file)
        .into_iter()
        .map(|(name, member)| (name, member, Arc::new(Mutex::new(Vec::new()))))
        .collect();
    // In one pass: of a solid archive a single file takes all before it.
    archive
        .extract_to(None, |meta| {
            let file = files.iter().find(|(_, member, _)| *member == meta.name);
            Ok(match file {
                Some((_, _, bytes)) => Box::new(Buffer(bytes.clone())) as Box<dyn Write>,
                None => Box::new(std::io::sink()),
            })
        })
        .map_err(|e| format!("Failed to extract RAR archive {}: {}", archive_path, e))?;
    Ok(files
        .into_iter()
        .map(|(name, _, bytes)| LocalRarFile {
            name,
            bytes: std::mem::take(&mut *bytes.lock()),
        })
        .collect())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_is_image_file() {
        assert!(is_image_file("page01.jpg"));
        assert!(is_image_file("page01.JPEG"));
        assert!(is_image_file("chapter/cover.png"));
        assert!(is_image_file("01.webp"));
        assert!(is_image_file("01.avif"));
        assert!(is_image_file("01.jxl"));
        assert!(!is_image_file("metadata.xml"));
        assert!(!is_image_file("comicinfo.json"));
        assert!(!is_image_file("style.css"));
        assert!(!is_image_file("chapter/._01.jpg"));
    }

    #[test]
    fn test_non_existent_file() {
        assert!(extract_rar_metadata("non_existent_archive.cbr".to_string()).is_err());
        assert!(
            extract_rar_pages("non_existent_archive.cbr".to_string(), ".".to_string()).is_err()
        );
    }

    /// An archive with `names` in it, each holding its own name.
    fn archive_of(folder: &Path, names: &[&str]) -> String {
        let mut builder = rars::Builder::new(rars::ArchiveVersion::Rar50);
        for name in names {
            let bytes = name.as_bytes().to_vec();
            builder.add_bytes(bytes.clone(), bytes, None, None).unwrap();
        }
        let path = folder.join("volume.cbr");
        builder.write_to_path(&path, None).unwrap();
        path.to_str().unwrap().to_string()
    }

    #[test]
    fn pages_go_to_the_folder_in_reading_order() {
        let folder = std::env::temp_dir().join(format!("rar-pages-{}", std::process::id()));
        let into = folder.join("pages");
        std::fs::create_dir_all(&into).unwrap();
        let archive = archive_of(
            &folder,
            &[
                "10.jpg",
                "2.WEBP",
                "._2.webp",
                "scan.bmp",
                "recovered_03.jpg",
                "extra/Cover.png",
                "a.srt",
            ],
        );

        extract_rar_pages(archive.clone(), into.to_str().unwrap().to_string()).unwrap();
        let mut pages: Vec<_> = std::fs::read_dir(&into)
            .unwrap()
            .map(|page| {
                let page = page.unwrap().path();
                let name = page.file_name().unwrap().to_str().unwrap().to_string();
                (name, std::fs::read_to_string(&page).unwrap())
            })
            .collect();
        pages.sort();
        let pages: Vec<_> = pages
            .iter()
            .map(|(a, b)| (a.as_str(), b.as_str()))
            .collect();
        assert_eq!(
            pages,
            [
                ("001.webp", "2.WEBP"),
                ("002.jpg", "10.jpg"),
                ("003.png", "extra/Cover.png"),
                ("004.jpg", "recovered_03.jpg"),
                ("005.jpg", "scan.bmp"),
            ]
        );

        let cover = extract_rar_metadata(archive.clone()).unwrap();
        assert_eq!(
            (cover.name.as_str(), cover.cover_image.as_slice()),
            ("volume", b"extra/Cover.png".as_slice())
        );
        let subtitles = extract_rar_subtitles(archive).unwrap();
        assert_eq!(subtitles.len(), 1);
        assert_eq!(
            (subtitles[0].name.as_str(), subtitles[0].bytes.as_slice()),
            ("a.srt", b"a.srt".as_slice())
        );
        std::fs::remove_dir_all(folder).unwrap();
    }

    #[test]
    fn unpadded_page_names_sort_by_number() {
        let mut names = ["10.jpg", "2.jpg", "01.jpg", "1.jpg", "11.jpg", "Page3.jpg"];
        names.sort_by(|a, b| natural_cmp(a, b));
        assert_eq!(
            names,
            ["1.jpg", "01.jpg", "2.jpg", "10.jpg", "11.jpg", "Page3.jpg"]
        );
    }
}
