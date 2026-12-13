# What the bibliography supports

[Project](../README.md) · [Study comparison CSV](../reference/evidence.csv)

## Which sources should guide the experiment?

Satapathy contributed 14 papers and Acharya seven, with 154 and 430 citation credits respectively. Frequency and citation credit identify different reading priorities. Neither measures the effect of EOG or EMG.

The eight comparisons below come from Table II of the evidence-synthesis paper. The R script checks their DOIs against the eligible corpus, not the experimental claims themselves. The comparisons are preliminary reading notes, not an exhaustive full-text appraisal.

| Starting point | What to check before comparing scores |
|---|---|
| [Jain and Ramakrishnan](https://doi.org/10.1109/JBHI.2023.3339713) | All four configurations have already been compared. Look for stage-specific effects and selective signal use. |
| [Ellis et al.](https://doi.org/10.1109/EMBC46164.2021.9630506) | Replacing a signal after training tests dependence on that input. Retraining a smaller model asks a different question. |
| [Chambon et al.](https://doi.org/10.1109/TNSRE.2018.2813138) | Check whether context length changes with channel count. |
| [Zhang et al.](https://doi.org/10.3390/brainsci14121201) | Compare EEG/EOG combinations within each dataset before generalizing across montages. |
| [Zhu et al.](https://doi.org/10.3390/bioengineering10050573) | Check for EEG content in EOG before attributing a gain to eye movements. |
| [Choi et al.](https://doi.org/10.1177/20552076231163783) | Match signal windows and feature extraction when comparing XGBoost results. |
| [Sharma et al.](https://doi.org/10.3390/ijerph19127176) | Compare wavelet and entropy features to neural approaches under similar conditions. |
| [Satapathy et al.](https://doi.org/10.1186/s12911-024-02522-2) | Distinguish testing on new epochs from testing on unseen participants. |

## Which concepts are connected?

The term EOG occurs in 5 of 20 keyword-covered papers in 2015–2019 and 7 of 58 in 2020–2024. The raw count increased while the share fell from 25% to 12.07%. Uneven coverage limits conclusions about the field. The overlap of EOG and EMG in six keyword lists provides a reading lead, not evidence that these papers retrained matched models.

## What remains unresolved?

A future comparison can hold the dataset, participants, test epochs, scoring rules and model family fixed across EEG, EEG + EOG, EEG + EMG and EEG + EOG + EMG. For each additional signal, count previously wrong predictions corrected and previously correct predictions lost. Break these changes down by the true and predicted stages. Two systems can have the same accuracy and correct different epochs.

For each candidate, record dataset and subset, channels and sampling, EMG representation, temporal context, participant split, training or perturbation, and per-stage outcomes. Separate information not yet checked from information absent in a reviewed full text. A bibliometric graph cannot determine whether a modality improves sleep staging.
