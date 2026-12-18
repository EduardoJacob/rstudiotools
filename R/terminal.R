#' Send command to new, or existing terminal
#'
#' @param command Send command to terminal
#' @param caption Caption
#' @param verbose Optional: display existing terminals
#'
#' @export
#'
#' @examples
#' \dontrun{
#' terminal(command="echo 'Hello World'",caption="new_terminal")
#' }
terminal = function(command, caption, verbose=FALSE) {
  # rstudiotools::terminal(command="./powershell/LMstudioStart.ps1",caption="LMstudio")

  # List all terminals BEFORE
  terminal_list = rstudioapi::terminalList()
  terminal_df = dplyr::bind_rows(lapply(terminal_list, function(x) {
    rstudioapi::terminalContext(x)
  }))

  if ( verbose ) print("Terminal Status before:")
  if ( verbose && nrow(terminal_df) > 0 ) {
    terminals = subset(terminal_df,select=c("handle","caption","running","busy"))
    print(as.data.frame(terminals))
  }

  # Find terminal_id for caption, if it exists, otherwise create new terminal
  if ( nrow(terminal_df) == 0 ) {
    terminal_id = NULL
  } else {
    terminal_id = terminal_df$handle[terminal_df$caption == caption]
    terminal_id = if (length(terminal_id) == 0) NULL else terminal_id[1]
  }

  if ( is.null(terminal_id) ) {
    terminal_id = rstudioapi::terminalCreate(caption = caption)
  } else {
    # Terminal may exist, but may not be Running
    terminal_running = terminal_df$running[terminal_df$caption == caption]
    if ( !terminal_running ) rstudioapi::terminalActivate(id=terminal_id)
  }

  # Ensure command is executed
  command = paste0(command, "\r")

  # Send command to terminal ( terminalSend() runs asynchronously, so it may not be executed immediately )
  rstudioapi::terminalSend(terminal_id,command)

  # Activate terminal
  rstudioapi::terminalActivate(terminal_id)

  if ( verbose ) {
    terminal_list = rstudioapi::terminalList()
    terminal_df = dplyr::bind_rows(lapply(terminal_list, function(x) {
      rstudioapi::terminalContext(x)
    }))

    print("Terminal Status after:")
    if ( nrow(terminal_df) > 0 ) {
      terminals = subset(terminal_df,select=c("handle","caption","running","busy"))
      print(as.data.frame(terminals))
    }
  }


}

# terminal(command="echo 'Hello World'",caption="second_terminal",verbose=T)




