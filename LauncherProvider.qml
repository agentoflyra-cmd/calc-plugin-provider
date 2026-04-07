import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  property var pluginApi: null
  property var launcher: null
  property string name: "Calc Provider"
  property string supportedLayouts: "list"
  readonly property string commandName: ">calc"
  property string activeQuery: ""
  property string queuedQuery: ""
  property string lastCompletedQuery: ""
  property string lastResult: ""
  property string lastError: ""

  Process {
    id: calcProcess

    stdout: StdioCollector {}
    stderr: StdioCollector {}

    onExited: function(exitCode) {
      root.lastCompletedQuery = root.activeQuery

      var stdoutText = String(calcProcess.stdout.text || "").trim()
      var stderrText = String(calcProcess.stderr.text || "").trim()

      if (exitCode === 0) {
        root.lastError = ""
        root.lastResult = stdoutText.length > 0 ? stdoutText : "No result"
      } else {
        root.lastResult = ""
        root.lastError = stderrText.length > 0 ? stderrText : "qalc failed"
      }

      if (root.queuedQuery && root.queuedQuery !== root.activeQuery) {
        var nextQuery = root.queuedQuery
        root.queuedQuery = ""
        root.startCalc(nextQuery)
        return
      }

      if (root.launcher) {
        root.launcher.updateResults()
      }
    }
  }

  function handleCommand(searchText) {
    return searchText.startsWith(commandName)
  }

  function commands() {
    return [{
      "name": commandName,
      "description": "Evaluate expressions with qalc",
      "icon": "calculator",
      "isTablerIcon": true,
      "onActivate": function() {
        launcher.setSearchText(commandName + " ")
      }
    }]
  }

  function getResults(searchText) {
    if (!searchText.startsWith(commandName)) {
      return []
    }

    var query = searchText.slice(commandName.length).trim()
    if (!query) {
      queuedQuery = ""
      activeQuery = ""
      return [{
        "name": "Type an expression",
        "description": "Example: " + commandName + " 1+2*3",
        "icon": "calculator",
        "isTablerIcon": true,
        "provider": root
      }]
    }

    if (query !== activeQuery && query !== lastCompletedQuery) {
      startCalc(query)
    } else if (query === activeQuery && calcProcess.running) {
      return [{
        "name": "Calculating...",
        "description": query,
        "icon": "loader-2",
        "isTablerIcon": true,
        "provider": root
      }]
    }

    if (query === lastCompletedQuery) {
      var output = lastError.length > 0 ? "qalc failed" : lastResult
      var description = lastError.length > 0 ? lastError : query

      return [{
        "name": output,
        "description": description,
        "icon": lastError.length > 0 ? "alert-circle" : "calculator",
        "isTablerIcon": true,
        "provider": root,
        "onActivate": function() {
          calcProcess.exec({
            "command": ["wl-copy", output]
          }),
          launcher.close()
        }
      }]
    }

    return [{
      "name": "Calculating...",
      "description": query,
      "icon": "loader-2",
      "isTablerIcon": true,
      "provider": root,
      "onActivate": function() {
        launcher.close()
      }
    }]
  }

  function startCalc(expr) {
    if (calcProcess.running) {
      queuedQuery = expr
      return
    }

    activeQuery = expr
    lastError = ""
    calcProcess.exec({
      "command": ["qalc", "-t", expr]
    })
  }
}
