resource "local_file" "page" {
  filename = "${path.root}/${var.filename}.html"
  content  = "<h1>${var.title}</h1>\n${var.content}"
}
