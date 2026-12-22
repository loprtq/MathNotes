function Div(el)
  if not quarto.doc.is_format("html")
      or not el.classes:includes("theorem")
      or not el.classes:includes("example") then
    return nil
  end

  local caption = el.content[1]
  local title = caption and caption.content and caption.content[1]
  if not title or title.t ~= "Span" or not title.classes:includes("theorem-title") then
    error("Missing generated title for example " .. el.identifier)
  end

  caption.content:remove(1)
  if pandoc.utils.stringify(caption):gsub("%s", ""):gsub("\u{a0}", "") == "" then
    el.content:remove(1)
  end

  local collapse_id = el.identifier .. "-contents"
  local header = pandoc.Div({
    pandoc.Div({pandoc.Plain(title)}, pandoc.Attr("", {
      "callout-title-container", "flex-fill"
    })),
    pandoc.Plain(pandoc.RawInline("html",
      "<div class='callout-btn-toggle d-inline-block border-0 py-1 ps-1 pe-0 float-end'><i class='callout-toggle'></i></div>"))
  }, pandoc.Attr("", {
    "callout-header", "d-flex", "align-content-center", "collapsed"
  }, {
    ["data-bs-toggle"] = "collapse",
    ["data-bs-target"] = "#" .. collapse_id,
    ["aria-controls"] = collapse_id,
    ["aria-expanded"] = "false",
    ["aria-label"] = "Toggle example"
  }))
  local body = pandoc.Div(el.content, pandoc.Attr("", {
    "callout-body-container", "callout-body"
  }))
  el.content = {
    header,
    pandoc.Div({body}, pandoc.Attr(collapse_id, {
      "callout-collapse", "collapse"
    }))
  }
  el.classes:extend({
    "callout", "callout-style-default", "callout-note", "no-icon", "callout-titled"
  })
  return el
end
