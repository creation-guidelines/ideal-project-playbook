-- The page of every source the playbook cites, each with an anchor by its id and who cites it, as reStructuredText. The page is the md column (`ikb compose`).
WITH
  cited AS (
    SELECT
      c.source_id AS id,
      string_agg(
        '`'
        || replace(o.name, '`', '')
        || ' <concepts.rst#'
        || o.id
        || '>`__',
        ', '
        ORDER BY
          c.rowid
      ) AS says
    FROM
      concept_sources c
      JOIN concepts o ON o.id = c.concept_id
    GROUP BY
      c.source_id
  )
SELECT
  md
FROM
  (
    SELECT
      -1 AS place,
      concat_ws(
        chr(10),
        '.. Written by ikb compose from the rows: change those, not this page.',
        '',
        'Sources',
        '======='
      ) AS md
    UNION ALL
    SELECT
      s.rowid,
      concat_ws(
        chr(10),
        CASE
          WHEN row_number() OVER (
            ORDER BY
              s.rowid
          ) > 1 THEN ''
        END,
        '',
        '.. _'
        || s.id
        || ':',
        '',
        s.title,
        repeat('-', strlen(s.title)),
        chr(10)
        || 'Url'
        || chr(10)
        || '    '
        || s.url,
        chr(10)
        || 'Author'
        || chr(10)
        || '    '
        || s.author,
        chr(10)
        || 'Year'
        || chr(10)
        || '    '
        || s.year,
        chr(10)
        || 'By'
        || chr(10)
        || '    '
        || s.by,
        chr(10)
        || 'Takes'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(s.takes, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Cited by'
        || chr(10)
        || '    '
        || c.says
      )
    FROM
      sources s
      LEFT JOIN cited c ON c.id = s.id
  )
ORDER BY
  place;
