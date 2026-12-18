-- ==========================================
-- THEOREM NUMBERING SYSTEM
-- ==========================================

local environments = {
    definition  = {prefix = "d", name = "Definition"},
    theorem     = {prefix = "t", name = "Theorem"},
    lemma       = {prefix = "l", name = "Lemma"},
    proposition = {prefix = "p", name = "Proposition"},
    corollary   = {prefix = "c", name = "Corollary"},
    example     = {prefix = "e", name = "Example"},
    remark      = {prefix = "r", name = "Remark"}
}

local counters = {}
local references = {}
local number_prefix = "0"


function Pandoc(doc)

    -- Read configuration
    if doc.meta["theorem-prefix"] then
        number_prefix = pandoc.utils.stringify(
            doc.meta["theorem-prefix"]
        )
    end

    -- Initialize counters
    for _, env in pairs(environments) do
        counters[env.prefix] = 0
    end

    -- FIRST PASS: Number environments
    doc:walk({
      Div = function(div)
  
          for class, env in pairs(environments) do
  
              if div.classes:includes(class) then
  
                  counters[env.prefix] =
                      counters[env.prefix] + 1
  
                  local number =
                      number_prefix .. "." ..
                      counters[env.prefix]
  
                  references[div.identifier] = {
                      name = env.name,
                      number = number
                  }
  
                  -- Create title as a paragraph
                  local title = pandoc.Para({
                      pandoc.Strong({
                          pandoc.Str(env.name .. " " .. number)
                      })
                  })
                  
                  -- Insert title as the first element
                  div.content:insert(1, title)
                  
                  div.classes:insert("theorem-block")
  
                  break
              end
          end
  
          return div
      end
  })

    -- SECOND PASS: Resolve references
    doc = doc:walk({
        Cite = function(cite)

            for _, citation in ipairs(cite.citations) do

                local id = citation.id
                local ref = references[id]

                if ref then

                    return pandoc.Link(
                        ref.name .. " " .. ref.number,
                        "#" .. id
                    )

                end
            end

            return nil
        end
    })

    return doc
end