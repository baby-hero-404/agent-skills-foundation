# Coverage and gap rounds

Read this file once per research task. In deep dive, read it at step 3 to build the topic map, and use it again at step 7 without reloading it. In decision, skip it at step 3 and read only **Gap rounds** at step 7, when an important question still lacks evidence; build no topic map. Overview never reads it.

## Topic map (deep dive)

Derive the topics from:

1. the user's goal, and any topic list they gave;
2. the table of contents and structure of the official documentation;
3. the structure of reference solutions (how comparable projects, guides or skills divide the subject);
4. known failure modes, risks and incidents;
5. version compatibility, operation and security, where the official documentation covers them.

Never use a ready-made topic list for a language or a field. Mark each topic the user did not list as `(added)`.

## Topic status

Give each topic exactly one status in the Coverage table, deciding in this order:

1. The user or the assigned scope excludes it: `out of scope: <the limit>`, for example a review handled separately.
2. It cannot apply to what is being studied: `not applicable`, with the reason in the last column, for example hosting fees when the system is only self-hosted.
3. You did not search for it: `not researched`.
4. You searched within the boundary and the evidence is too thin, for example a name in a table of contents only: `searched, not enough evidence`.
5. You read a fitting source: `verified`.

Missing evidence never makes a topic `not applicable` or `out of scope`. Finding that the user's list misses a topic does not oblige you to research a topic the user excluded.

## Gap rounds

1. After the first pass, list the gaps that could change the conclusion or the decision. With no such gap, run no round.
2. For each gap, search with a targeted query within the boundary: the missing fact, the original of a second-hand claim, or the condition under which a claim fails.
3. Run at most two extra rounds unless the user allows more. After each round, update the sources, counts and marks.
4. Stop at the first condition that holds:
   1. the important questions have fitting evidence;
   2. the last round added no new fact;
   3. the user's limit is reached;
   4. what is missing needs an experiment, access or data you do not have.
5. Under Gaps, name the stop condition and what would close each remaining gap. Widening the boundary (another folder, the web) needs the user's permission.
