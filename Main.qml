import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  property var pluginApi: null
  property var launcher: null
  property string name: "Calc Provider"
  readonly property string commandName: ">calc"

  function handleCommand(searchText) {
    return searchText.startsWith(commandName)
  }

  function commands() {
    return [{
      "name": commandName,
      "description": "calc by qalc",
      "icon": "search",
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
      return [{
        "name": "Calc",
        "title": "Type an expression",
        "subtitle": "Example: " + commandName + " 1+2*3",
        "description": "Evaluate with qalc",
        "icon": "calculator",
        "isTablerIcon": true
      }]
    }

    var output = runCalc(query)
    return [{
      "name": "Result",
      "title": output,
      "subtitle": query,
      "description": "Calculate result",
      "icon": "star",
      "isTablerIcon": true,
      "onActivate": function() {
        launcher.close()
      }
    }]
  }

  function runCalc(expr) {
    try {
      let result = exec("qalc", ["-t", expr])
      result = String(result || "").trim()
      return result.length > 0 ? result : "No result"
    } catch (error) {
      return "qalc failed: " + error
    }
  }
}
