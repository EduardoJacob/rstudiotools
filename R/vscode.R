#' Opens current document in VScode
#'
#' @description
#' Opens current document in VScode
#'
#'
#' @export
vscode = function() {
  context = rstudioapi::getActiveDocumentContext()
  member = context[["path"]]

  rstudioapi::documentClose()
  system2(
    command = "code",
    args = shQuote(member),
    wait = FALSE
  )
}
