# Chen et al. (2024) 果蝇海拔分布分析复现与扩展

## 1. 项目简介

本项目使用 Chen et al. (2024) 公开的果蝇野外采样数据，
复现不同果蝇物种在低、中、高海拔的分布比例图，
并在此基础上构建海拔分布指数，比较同一物种在
Kirrama 和 Paluma 两条山地样带中的海拔分布是否一致。

本项目包括两个部分：

1. 复现原研究中的果蝇海拔分布模式；
2. 基于公开数据进行描述性扩展分析，量化并比较两条样带中的物种海拔分布位置。

论文：

Chen et al. (2024).  
*Limits to species distributions on tropical mountains shift from high temperature to competition as elevation increases*.  
Ecological Monographs.  
https://doi.org/10.1002/ecm.1597

作者公开的代码和数据：

https://github.com/Jinlinc/DistributionRegulators


## 2. 研究问题

本项目尝试回答以下问题：

1. 不同果蝇物种的海拔分布是否存在明显差异？
2. 同一物种在两条山地样带中的海拔分布是否一致？
3. 这种一致性是否可能受到低样本量物种的影响？


## 3. 数据

本项目使用的数据文件为：

`pupaeSamplingCore.csv`

本项目不重新上传或分发作者的原始数据。

如需运行代码，请从作者的公开仓库下载：

https://github.com/Jinlinc/DistributionRegulators

下载后，将：

`Analysis/Data/pupaeSamplingCore.csv`

放入本项目本地的：

`Data/pupaeSamplingCore.csv`

数据的使用与引用应遵循作者原仓库中的说明。

数据来自作者公开的 GitHub 仓库。主要变量包括：

- `Transect`：山地样带，包括 Kirrama 和 Paluma；
- `Site`：采样站点；
- `Host`：由采集样品中羽化得到的果蝇物种。

根据原研究代码，将采样站点划分为：

- Low：低海拔；
- Medium：中海拔；
- High：高海拔。

数据清洗过程中：

1. 删除缺少物种名或采样地点的记录；
2. 按照原研究代码排除未纳入主要分析的类群；
3. 将 `palidifrons` 统一修正为 `pallidifrons`；
4. 分别统计每条样带、每个物种在不同海拔的采集数量和比例。


## 4. 分析方法

### 4.1 海拔分布比例

首先统计每个物种在低、中、高海拔采集到的个体数量，
再计算各海拔个体数占该物种总采集数量的比例。

该分析用于复现作者公开数据中所呈现的果蝇海拔分布模式。


### 4.2 海拔分布指数

为了使用一个数值概括物种的海拔分布位置，
将三种海拔赋值为：

- Low = 0；
- Medium = 0.5；
- High = 1。

海拔分布指数的计算公式为：

Elevation index =
(0 × N_low + 0.5 × N_medium + 1 × N_high) /
(N_low + N_medium + N_high)

指数越接近0，说明该物种越偏向低海拔；
指数越接近1，说明该物种越偏向高海拔。


### 4.3 跨样带相关性

使用 Pearson 相关系数比较各物种在 Kirrama 和 Paluma
两条样带中的海拔分布指数。

此外，为初步判断低样本量的影响，又进行了一次敏感性分析：
只保留在两条样带中都至少采集到10只个体的物种，
重新计算相关系数。


## 5. 分析结果

### 5.1 果蝇物种的海拔分布

不同果蝇物种表现出明显不同的海拔分布模式。

- `bunnanda`、`pandora` 和 `bipectinata` 总体偏向低海拔；
- `pseudotakahashii` 在两条样带中均只在高海拔采集到；
- `pallidifrons` 和 `birchii` 总体偏向较高海拔；
- `rubida` 和 `sulfurigaster` 的分布相对居中；
- `pseudoananassae` 在两条样带中的分布差异较明显。

![不同物种在低、中、高海拔的分布比例](my_output/distribution_plot.png)


### 5.2 海拔分布指数

两条样带中的物种海拔分布指数总体呈现相似排序。

其中：

- `pseudotakahashii` 的指数在两条样带中均为1；
- `pallidifrons` 的指数分别约为0.760和0.766；
- `birchii` 的指数分别约为0.654和0.625；
- `bunnanda` 在两条样带中的指数均为0。

![果蝇物种海拔分布指数](my_output/elevation_index_plot.png)


### 5.3 跨样带一致性

全部9个物种的 Pearson 相关分析结果为：

- r = 0.918；
- p = 0.00047；
- n = 9。

这一结果表明，在 Kirrama 样带中偏向高海拔的物种，
在 Paluma 样带中通常也偏向高海拔；
偏向低海拔的物种也表现出类似的跨样带一致性。


### 5.4 样本量敏感性分析

部分物种的样本量较小。例如：

- Kirrama 样带中的 `bunnanda` 只有1只；
- Kirrama 样带中的 `pandora` 只有3只；
- 两条样带中的 `sulfurigaster` 均只有7只。

因此，只保留两条样带中采样量均不少于10只的物种，
得到5个物种。重新计算得到：

- r = 0.864；
- p = 0.059；
- n = 5。

排除低样本量物种后，相关方向和效应大小仍然较强，
但由于物种数量从9个减少到5个，统计不确定性明显增加。

因此，不能将 p > 0.05 简单解释为两条样带之间不存在关系。


## 6. 初步结论

本项目得到以下初步结论：

1. 不同果蝇物种的海拔分布存在明显差异；
2. 多数物种在两条山地样带中表现出相似的海拔分布位置；
3. 跨样带海拔分布指数呈较强正相关；
4. 排除低样本量物种后，相关方向仍然保持，但不确定性增大；
5. 这些结果支持物种海拔分布具有一定重复性，但不能仅凭本分析确定其形成机制。


## 7. 分析局限

本项目存在以下局限：

1. 海拔仅被划分为低、中、高三个等级，可能损失连续海拔信息；
2. 不同物种的采样量差异较大；
3. 部分物种的样本量较小，极端指数可能不稳定；
4. Pearson 相关分析将不同物种视为相互独立，尚未考虑物种间的系统发育关系；
5. 本分析只能描述分布模式，不能证明温度耐受性或种间竞争导致了这些分布；
6. 两条样带之间的局部气候、资源和群落组成差异尚未被纳入分析。


## 8. 文件说明

- `01_reproduce_distribution.R`  
  数据读取、清洗、分布比例计算和分布图绘制。

- `02_elevation_index.R`  
  海拔分布指数、跨样带相关分析和样本量敏感性分析。

- `my_output/distribution_plot.png`  
  不同物种在低、中、高海拔的分布比例图。

- `my_output/distribution_summary.csv`  
  分布比例汇总数据。

- `my_output/elevation_index.csv`  
  各物种的海拔分布指数。

- `my_output/elevation_index_plot.png`  
  两条样带海拔分布指数比较图。

- `my_output/sensitivity_analysis.csv`  
  样本量敏感性分析使用的数据。

- `my_output/sessionInfo.txt`  
  本次分析所使用的R版本、操作系统和软件包版本。

## 9. 运行方法

本项目使用R和tidyverse。

首次使用时安装tidyverse：

`install.packages("tidyverse")`

每次重新打开RStudio后加载tidyverse：

`library(tidyverse)`

依次运行以下两个脚本：

1. `01_reproduce_distribution.R`
2. `02_elevation_index.R`


## 10. 复现与扩展的界限

`distribution_plot.png` 是对作者公开数据中果蝇海拔分布模式的复现。

`elevation_index_plot.png` 和跨样带相关性分析，
是本项目在公开数据基础上完成的描述性扩展，
并非原论文中的分析结果或原始图表。


## 11. AI辅助说明

本项目在学习和分析过程中使用了生成式AI，
辅助解释R语言语法、构建代码框架、排查运行问题和完善项目说明。

数据处理和分析代码均在本地实际运行，
分析结果与原始汇总数据进行了核对。

在进一步使用或展示本项目之前，
仍需确保本人能够解释每一步数据处理、
统计分析和结果的局限性。