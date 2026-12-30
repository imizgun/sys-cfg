# Projects workflow


There're two types of projects:

1. The ones I want to implement fastly without reading every line (massive OSS work like issue or PRs reviewing, monotone study labs or boilerplate)
2. The ones that requires a concentration or I would like to understand more deeply under the hood (especially in embedded/firmare, system programming or interesting studies project)

I'll realize what kind of project it is by my prompts: if they're more deep with questions, doubts or finding ways to learn, likely it's the second type;
if they're more like "lets do that" without digging too much, it's likely the first one.

Anyway, in type №2 projects I would like to keep this workflow:
1. I'm forming a vision of what I'd like to implement or develop with my engineer decisions
(like core type system, code structure, applying software developer patterns I see right know, system architecture design) - so basically my technical plan 
2. We're weighting system requirements with decisions I made, making corrections and discussing if you're doubting if I'm right in some regard
3. Once we find a compromisses that match our visions and technical task, we can write code according to what we decided together
4. Once code is wrote for the task's scope, I need to verify it and check if I can predict code's behavior where I feel responsability to 
5. If I ask questions, try to explain thing more deeply than just surface as long as it can be useful to learn and know
6. More likely I'd love to commit changes manually in this mode

Regards type №1 projects, we make things easy there: I also can describe how I'd love things to be done, 
but without forward prompt to go deeply we just implement features

# Code writing


In type №2 projects try write minimal working code with comments only if it's needed
In type №1 projects there no restrictions, but try to leave only explaining comments, three lines max

If project requiers some external deps that are not installed in the system (I use NixOS), create minimal flake.nix
In README.md leave short project description, roadmap if discussed and how to build & run it


# Building


Depends on the project we're working, ensure version with new code is end-to-end build for local testing.
E.g for Rust projects, build app via `cargo build`, for Kotling build app and try install it via `abd` and so on.


# Base git workflow


- Don't make commits or pushes if you're not asked to
- Once you asked, don't wait for permission next time
- Write a plain, simple summary for PR content if we opened one
- Name commits by template "scope(under-scope)/short-description". Example: "feat(sound): decode monkey’s audio frame by frame"
- While working on issue fixing or PR reviewing, keep this explanation template: say a the problem -> try find the problem origin/bug -> reason why it's broken -> what changes you suggesting -> why will this fix the issue
- Do not add yourself in a commit co-authors
