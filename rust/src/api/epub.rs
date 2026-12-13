use epub::doc::EpubDoc;
use regex::Regex;
use std::collections::HashMap;
use std::fs;
use std::io::{Cursor, Read, Seek};
use std::path::{Path, PathBuf};
use std::sync::OnceLock;
use zip::ZipArchive;

#[derive(Debug, Clone)]
pub struct EpubChapter {
    pub name: String,
    pub content: String,
    pub path: String,
}

#[derive(Debug, Clone)]
pub struct EpubResource {
    pub name: String,
    pub content: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct EpubNovel {
    pub name: String,
    pub cover: Option<Vec<u8>>,
    pub summary: Option<String>,
    pub author: Option<String>,
    pub artist: Option<String>,
    pub chapters: Vec<EpubChapter>,
    pub images: Vec<EpubResource>,
    pub stylesheets: Vec<EpubResource>,
}

pub fn parse_epub_from_path(epub_path: String, full_data: bool) -> Result<EpubNovel, String> {
    let path = Path::new(&epub_path);

    if !path.exists() {
        return Err(format!("EPUB file not found: {}", epub_path));
    }

    // Open EPUB file
    let mut doc = EpubDoc::new(&epub_path).map_err(|e| format!("Failed to open EPUB: {}", e))?;

    // Parse using common logic
    parse_epub_with_doc(&mut doc, Some(&epub_path), None, full_data)
}

pub fn parse_epub_from_bytes(epub_bytes: Vec<u8>, full_data: bool) -> Result<EpubNovel, String> {
    let shared: std::sync::Arc<[u8]> = epub_bytes.into();

    let cursor = Cursor::new(std::sync::Arc::clone(&shared));
    let mut doc =
        EpubDoc::from_reader(cursor).map_err(|e| format!("Failed to parse EPUB: {}", e))?;

    parse_epub_with_doc(&mut doc, None, Some(shared), full_data)
}

/// Internal function to parse EPUB from EpubDoc
/// Handles both file path and bytes sources
fn parse_epub_with_doc<R: Read + Seek>(
    doc: &mut EpubDoc<R>,
    epub_path: Option<&str>,
    epub_bytes: Option<std::sync::Arc<[u8]>>,
    full_data: bool,
) -> Result<EpubNovel, String> {
    // Extract metadata
    let name = doc
        .mdata("title")
        .map(|m| m.value.clone())
        .unwrap_or_else(|| "Untitled".to_string());

    let author = doc.mdata("creator").map(|m| m.value.clone());
    let artist = doc.mdata("contributor").map(|m| m.value.clone());
    let summary = doc.mdata("description").map(|m| m.value.clone());
    // Extract cover
    let cover = doc.get_cover().map(|(data, _mime)| data);
    // Only extract chapters, cover, and resources if full_data is true
    let (chapters, images, stylesheets) = if full_data {
        // Each section of the spine, named by the table of contents; one it
        // leaves out by its own first heading or title, else as the part after
        // the last one named there ("Chapter 3 · 2").
        let spine = doc.spine.clone();
        let toc = doc.toc.clone();
        let mut toc_names = HashMap::new();
        toc_names_by_spine(doc, &toc, &mut toc_names);
        let mut last_named: Option<(String, usize)> = None;
        let mut chapters: Vec<EpubChapter> = Vec::with_capacity(spine.len());
        for (idx, item) in spine.iter().enumerate() {
            let content = doc
                .get_resource_str(&item.idref)
                .map(|(c, _)| c)
                .unwrap_or_default();
            let toc_name = toc_names
                .get(&idx)
                .cloned()
                .or_else(|| find_chapter_name_from_toc(&toc, &item.idref));
            let chapter_name = match toc_name {
                Some(toc_name) => {
                    last_named = Some((toc_name.clone(), 1));
                    toc_name
                }
                None => match own_heading(&content, &name) {
                    Some(heading) => heading,
                    None => match last_named.as_mut() {
                        Some((named, part)) => {
                            *part += 1;
                            format!("{} · {}", named, part)
                        }
                        None => format!("Chapter {}", idx + 1),
                    },
                },
            };
            chapters.push(EpubChapter {
                name: chapter_name,
                content,
                path: item.idref.clone(),
            });
        }

        // Extract resources with content only if we have a file path
        let (stylesheets, images) = if let Some(path) = epub_path {
            extract_resources_with_content(path).unwrap_or_else(|_| (vec![], vec![]))
        } else if let Some(bytes_arc) = epub_bytes {
            extract_resources_with_content_from_bytes(&bytes_arc)
                .unwrap_or_else(|_| (vec![], vec![]))
        } else {
            (vec![], vec![])
        };

        (chapters, images, stylesheets)
    } else {
        // Only metadata, no full data
        (vec![], vec![], vec![])
    };

    Ok(EpubNovel {
        name,
        cover,
        summary,
        author,
        artist,
        chapters,
        images,
        stylesheets,
    })
}

/// Extract CSS and image files with their binary content from EPUB (file path version)
fn extract_resources_with_content(
    epub_path: &str,
) -> Result<(Vec<EpubResource>, Vec<EpubResource>), String> {
    let file = fs::File::open(epub_path).map_err(|e| format!("Cannot open EPUB file: {}", e))?;
    let archive = ZipArchive::new(file).map_err(|e| format!("Invalid ZIP archive: {}", e))?;
    extract_resources_from_archive(archive)
}

/// Extract CSS and image files with their binary content from EPUB (bytes version)
fn extract_resources_with_content_from_bytes(
    epub_bytes: &[u8],
) -> Result<(Vec<EpubResource>, Vec<EpubResource>), String> {
    let cursor = Cursor::new(epub_bytes);
    let archive = ZipArchive::new(cursor).map_err(|e| format!("Invalid ZIP archive: {}", e))?;
    extract_resources_from_archive(archive)
}

/// Internal function to extract resources from a ZipArchive
fn extract_resources_from_archive<R: Read + Seek>(
    mut archive: ZipArchive<R>,
) -> Result<(Vec<EpubResource>, Vec<EpubResource>), String> {
    let mut stylesheets = Vec::new();
    let mut images = Vec::new();

    for i in 0..archive.len() {
        let mut file = archive
            .by_index(i)
            .map_err(|e| format!("Cannot read archive entry: {}", e))?;

        let name = file.name().to_string();
        let lower = name.to_lowercase();

        if lower.ends_with(".css") {
            let mut content = Vec::new();
            file.read_to_end(&mut content)
                .map_err(|e| format!("Cannot read CSS file: {}", e))?;

            stylesheets.push(EpubResource { name, content });
        } else if lower.ends_with(".jpg")
            || lower.ends_with(".jpeg")
            || lower.ends_with(".png")
            || lower.ends_with(".gif")
            || lower.ends_with(".svg")
            || lower.ends_with(".webp")
        {
            let mut content = Vec::new();
            file.read_to_end(&mut content)
                .map_err(|e| format!("Cannot read image file: {}", e))?;

            images.push(EpubResource { name, content });
        }
    }

    Ok((stylesheets, images))
}

/// The table of contents' names by spine index, the first one for a section
/// that several entries point into.
fn toc_names_by_spine<R: Read + Seek>(
    doc: &EpubDoc<R>,
    toc: &[epub::doc::NavPoint],
    names: &mut HashMap<usize, String>,
) {
    for nav_point in toc {
        let content = nav_point.content.to_string_lossy();
        let file = content.split('#').next().unwrap_or_default();
        let label = nav_point.label.trim();
        if !label.is_empty() {
            if let Some(idx) = doc.resource_uri_to_chapter(&PathBuf::from(file)) {
                names.entry(idx).or_insert_with(|| label.to_string());
            }
        }
        toc_names_by_spine(doc, &nav_point.children, names);
    }
}

/// A section's own name: its first h1 to h3, else its title, as plain text;
/// none when it is empty, too long to be a name, or the book's title.
fn own_heading(content: &str, book_title: &str) -> Option<String> {
    static PATTERNS: OnceLock<[Regex; 4]> = OnceLock::new();
    let [heading, title, tags, spaces] = PATTERNS.get_or_init(|| {
        [
            Regex::new(r"(?is)<h[1-3][^>]*>(.*?)</h[1-3]>").unwrap(),
            Regex::new(r"(?is)<title[^>]*>(.*?)</title>").unwrap(),
            Regex::new(r"(?s)<[^>]+>").unwrap(),
            Regex::new(r"\s+").unwrap(),
        ]
    });
    for pattern in [heading, title] {
        if let Some(found) = pattern.captures(content) {
            let text = tags.replace_all(&found[1], " ");
            let text = decode_entities(&spaces.replace_all(&text, " "));
            let text = text.trim();
            if !text.is_empty() && text.chars().count() <= 120 && text != book_title.trim() {
                return Some(text.to_string());
            }
        }
    }
    None
}

fn decode_entities(text: &str) -> String {
    static NUMERIC: OnceLock<Regex> = OnceLock::new();
    let numeric = NUMERIC.get_or_init(|| Regex::new(r"&#([xX]?)([0-9a-fA-F]+);").unwrap());
    let text = numeric.replace_all(text, |c: &regex::Captures| {
        let radix = if c[1].is_empty() { 10 } else { 16 };
        u32::from_str_radix(&c[2], radix)
            .ok()
            .and_then(char::from_u32)
            .map(String::from)
            .unwrap_or_default()
    });
    text.replace("&nbsp;", " ")
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&quot;", "\"")
        .replace("&apos;", "'")
        .replace("&amp;", "&")
}

/// Helper function to find chapter name from TOC by resource ID
/// Recursively searches through navigation points to match the chapter ID
fn find_chapter_name_from_toc(toc: &[epub::doc::NavPoint], resource_id: &str) -> Option<String> {
    for nav_point in toc {
        let path_str = nav_point.content.to_string_lossy();

        // Check if this TOC entry matches the resource ID
        if path_str.contains(resource_id) || path_str.ends_with(&format!("{}.xhtml", resource_id)) {
            return Some(nav_point.label.clone());
        }

        // Recursively search in children
        if let Some(found_name) = find_chapter_name_from_toc(&nav_point.children, resource_id) {
            return Some(found_name);
        }
    }
    None
}

/// Get chapter content from EPUB by path
pub fn get_chapter_content(epub_path: String, chapter_path: String) -> Result<String, String> {
    let mut doc = EpubDoc::new(&epub_path).map_err(|e| format!("Failed to open EPUB: {}", e))?;

    // Find and get the chapter content
    let (content, _mime) = doc
        .get_resource_str(&chapter_path)
        .ok_or_else(|| format!("Failed to read chapter: {}", chapter_path))?;

    Ok(content)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn heading_is_the_sections_own_name() {
        let html = "<body><h2>Chapter <i>One</i></h2><p>x</p></body>";
        assert_eq!(own_heading(html, "Book").as_deref(), Some("Chapter One"));
    }

    #[test]
    fn heading_equal_to_the_book_title_or_too_long_is_no_name() {
        assert_eq!(own_heading("<h1> Book </h1>", "Book"), None);
        let long = format!("<h1>{}</h1>", "a".repeat(121));
        assert_eq!(own_heading(&long, "Book"), None);
    }

    #[test]
    fn title_is_used_without_a_heading() {
        let html = "<head><title>Intro</title></head><p>x</p>";
        assert_eq!(own_heading(html, "Book").as_deref(), Some("Intro"));
    }

    #[test]
    fn entities_are_decoded_once() {
        assert_eq!(decode_entities("a&nbsp;&lt;b&gt; &#65;&#x42; &amp;lt;"), "a <b> AB &lt;");
    }
}
