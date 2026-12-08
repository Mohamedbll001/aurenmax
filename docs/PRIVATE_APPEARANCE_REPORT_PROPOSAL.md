# Proposal for richer private appearance reports

**Sprint 05B · For product review**

## Commercial value

Offer more ways to choose, try and remember a style using data already available on the device. A useful report can give a person one practical next step they chose themselves, such as testing a frame shape at an optician or saving a low-maintenance haircut reference. This works with the existing bundled detector, local rule tables, history and routines. An offline prototype needs no additional model or service.

| Feature | Proposal |
| --- | --- |
| Private report | Show the available landmarks and photo-plane ratios with short measurement explanations. Use a neutral outline illustration with no photo by default. Give users control over saving, deleting and any future export. |
| Styling and fit | Let users choose hairstyle, beard, glasses, grooming or skincare. Optional preferences such as time to style, beard growth or frame comfort should come from the person. Use plain-language comparisons, preferably with a short list they can show a stylist or optician. |
| Skincare and habits | Link to self-reported observations and the existing routine builder. Keep any habit progress separate from face geometry. Preserve access to privacy controls and wellbeing support across tiers. |
| Premium preview | Consider richer report organization, saved style notes and a photo-free barber or optician card. Keep basic findings, uncertainty and private deletion in the core experience. Validate demand using an offline preview before any billing work. |

## Measurement and Beauty Score feasibility

The current landmarks can support projected measurements on an accepted front photo. Camera distance, lens, pose, lighting, grooming, expression, occlusion and detector variance change the input. Eye-line leveling corrects rotation in the picture plane. Depth, absolute physical dimensions and a calibrated estimate of true left/right symmetry would require a different acquisition and validation process. The side photo is a visual reference. [ML Kit face detection concepts](https://developers.google.com/ml-kit/vision/face-detection/face-detection-concepts) · [Short-distance portrait projection study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5876805/)

A weighted Beauty Score could be calculated mechanically. Its weights, scale and reference population would define a subjective preference, and better repeatability would only make that preference more consistently applied. Research has found preference differences both between individuals and across cultural samples. Combining silhouette, ratios or perceived symmetry provides no validated objective rank. [Cross-cultural face preferences study](https://pubmed.ncbi.nlm.nih.gov/31068092/) · [Individual preferences study](https://doi.org/10.1016/j.cub.2021.03.013)

A low score, a score that changes with lighting, or a comparison to other users could reinforce appearance checking, shame or pressure to rescan. Experimental literature on idealized social images supports concern about appearance comparison and body dissatisfaction. It does not establish an effect size for AurenMax or a numerical score. Face metrics and photos also carry privacy risks even when a score is hidden. [Systematic review of experimental body-image research](https://link.springer.com/article/10.1007/s40894-022-00179-4)

## Product decision for review

Keep the descriptive report, user-selected plans, private style experiments and the existing habit-based progress score. Use qualitative capture coverage and uncertainty to explain which measurements are available. For future photo comparisons, first measure how much results vary under repeated, comparable captures. Give people the option to hide geometry and keep only styling notes or routine choices.

Separate any future Beauty Score specification revision from the commercial report plan. It requires explicit owner approval and a product, wellbeing, privacy and fairness review before implementation. There is no attractiveness ranking in this sprint.
