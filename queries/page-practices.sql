-- The page of the playbook's practices: each in full, with an anchor by its id, how it is related and its sources, as reStructuredText. The page is the md column (`ikb compose`).
WITH
  -- what a relation may name, and where it is read; an entry of the log is linked by its page, as its id begins with a day, which no address on the site may
  target AS (
    SELECT
      id,
      name,
      'concepts.rst#'
      || id AS address
    FROM
      concepts
    UNION ALL
    SELECT
      id,
      title,
      'backlog.rst#'
      || id
    FROM
      backlog
    UNION ALL
    SELECT
      id,
      title,
      'session_log.rst'
    FROM
      session_log
  ),
  -- each relation is read from both its ends: what a practice says of others first, then what is said of it
  tie AS (
    SELECT
      from_id AS id,
      to_id AS other,
      '→ '
      || relation AS label,
      note,
      rowid AS place
    FROM
      relations
    UNION ALL
    SELECT
      to_id,
      from_id,
      '← '
      || relation,
      note,
      rowid + 100000
    FROM
      relations
  ),
  tied AS (
    SELECT
      t.id,
      string_agg(
        '    - '
        || t.label
        || ': `'
        || replace(o.name, '`', '')
        || ' <'
        || o.address
        || '>`__'
        || coalesce(
          ' — '
          || replace(
            regexp_replace(t.note, '`+([^`]+)`+', '``\1``', 'g'),
            chr(10),
            chr(10)
            || '      '
          ),
          ''
        ),
        chr(10)
        ORDER BY
          t.place
      ) AS says
    FROM
      tie t
      JOIN target o ON o.id = t.other
    GROUP BY
      t.id
  ),
  sourced AS (
    SELECT
      c.concept_id AS id,
      string_agg(
        '`'
        || replace(s.title, '`', '')
        || coalesce(
          ' <'
          || s.url
          || '>`__', '`'
        ),
        ', '
        ORDER BY
          s.rowid
      ) AS says
    FROM
      concept_sources c
      JOIN sources s ON s.id = c.source_id
    GROUP BY
      c.concept_id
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
        'Concepts',
        '========'
      ) AS md
    UNION ALL
    SELECT
      c.rowid,
      concat_ws(
        chr(10),
        CASE
          WHEN row_number() OVER (
            ORDER BY
              c.rowid
          ) > 1 THEN ''
        END,
        '',
        '.. _'
        || c.id
        || ':',
        '',
        c.name,
        repeat('-', strlen(c.name)),
        chr(10)
        || 'Summary'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(c.summary, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Tags'
        || chr(10)
        || '    '
        || array_to_string(c.tags, ', '),
        chr(10)
        || 'Relations'
        || chr(10)
        || t.says,
        chr(10)
        || 'Sources'
        || chr(10)
        || '    '
        || s.says
      )
    FROM
      concepts c
      LEFT JOIN tied t ON t.id = c.id
      LEFT JOIN sourced s ON s.id = c.id
  )
ORDER BY
  place;
