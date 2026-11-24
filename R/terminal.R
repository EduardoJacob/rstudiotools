#' Send command to new, or existing terminal
#'
#' @param command Send command to terminal
#' @param caption Caption
#'
#' @export
#'
#' @examples
#' \dontrun{
#' terminal(command="echo 'Hello World'",caption="new_terminal")
#' }
terminal = function(command, caption) {

  # List all terminals
  terminal_list = rstudioapi::terminalList()

  terminal_df = dplyr::bind_rows(lapply(terminal_list, function(x) {
    rstudioapi::terminalContext(x)
  }))

  rownames(terminal_df) = NULL

  # Find terminal_id for caption, if it exists, otherwise create new terminal
  if ( nrow(terminal_df) == 0 ) {
    terminal_id = NULL
  } else {
    terminal_id = terminal_df$handle[terminal_df$caption == caption]
    terminal_id = if (length(terminal_id) == 0) NULL else terminal_id[1]
  }

  if (is.null(terminal_id)) terminal_id = rstudioapi::terminalCreate(caption = caption)

  # Ensure command is executed
  command = paste0(command, "\r")

  # Send command to terminal
  rstudioapi::terminalSend(terminal_id,command)

  # Activate terminal
  rstudioapi::terminalActivate(terminal_id)

}

# terminal(command="echo 'Hello World'",caption="second_terminal")




