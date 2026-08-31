# ============================================================
# Chen et al. (2024) 果蝇海拔分布图复现
#
# 数据来源：
# DistributionRegulators/Analysis/Data/pupaeSamplingCore.csv
#
# 分析目的：
# 计算不同果蝇物种在低、中、高海拔的采集比例，
# 并比较两条山地样带中的物种分布。
# ============================================================


# ------------------------------------------------------------
# 1. 加载数据处理和作图工具
# ------------------------------------------------------------

library(tidyverse)


# ------------------------------------------------------------
# 2. 检查数据文件是否存在
# ------------------------------------------------------------

file.exists("Data/pupaeSamplingCore.csv")


# ------------------------------------------------------------
# 3. 读取原始数据
# ------------------------------------------------------------

raw_data <- read_csv(
  "Data/pupaeSamplingCore.csv",
  show_col_types = FALSE
)


# 查看数据的结构
glimpse(raw_data)


# 查看数据的前六行
head(raw_data)


# ------------------------------------------------------------
# 4. 清洗数据
# ------------------------------------------------------------

clean_data <- raw_data %>%
  
  # 删除没有物种名称的记录
  filter(!is.na(Host)) %>%
  
  # 删除没有采样地点的记录
  filter(!is.na(Site)) %>%
  
  # 按照原论文分析代码，
  # 排除没有纳入主要分析的类群
  filter(
    !Host %in% c(
      "Drosophila sp. 1",
      "sulfurigaster complex",
      "serrata",
      "immigrans"
    )
  ) %>%
  
  # 修正一个物种名称，并划分海拔类型
  mutate(
    
    # 将 palidifrons 修正为 pallidifrons
    Host = if_else(
      Host == "palidifrons",
      "pallidifrons",
      Host
    ),
    
    # 根据采样地点划分低、中、高海拔
    Elevation = case_when(
      Site %in% c("K070", "P070") ~ "Low",
      Site %in% c("K390", "P350") ~ "Medium",
      TRUE                         ~ "High"
    ),
    
    # 规定海拔类别的排列顺序
    Elevation = factor(
      Elevation,
      levels = c("High", "Medium", "Low")
    )
  )


# ------------------------------------------------------------
# 5. 检查清洗后的数据
# ------------------------------------------------------------

# 查看清洗后还剩多少条记录
nrow(clean_data)


# 查看每个物种在不同海拔采集到的数量
count(
  clean_data,
  Host,
  Elevation
)


# ------------------------------------------------------------
# 6. 汇总不同物种的海拔分布
# ------------------------------------------------------------

distribution_summary <- clean_data %>%
  
  # 统计每条样带、每个物种、每种海拔的个体数量
  count(
    Transect,
    Host,
    Elevation,
    name = "Number"
  ) %>%
  
  # 对每条样带中的每个物种分别进行计算
  group_by(
    Transect,
    Host
  ) %>%
  
  # 计算该物种在不同海拔所占的比例
  mutate(
    Proportion = Number / sum(Number)
  ) %>%
  
  # 取消分组，避免影响后续操作
  ungroup()


# 在控制台中显示汇总结果
print(distribution_summary)


# ------------------------------------------------------------
# 7. 绘制果蝇物种海拔分布图
# ------------------------------------------------------------

distribution_plot <- ggplot(
  data = distribution_summary,
  mapping = aes(
    x = Host,
    y = Proportion,
    fill = Elevation
  )
) +
  
  # 绘制堆积柱状图
  geom_col(
    width = 0.8
  ) +
  
  # 分别显示两条山地样带
  facet_grid(
    Transect ~ .
  ) +
  
  # 设置不同海拔的颜色
  scale_fill_manual(
    values = c(
      "High"   = "#377EB8",
      "Medium" = "#4DAF4A",
      "Low"    = "#FFCC33"
    )
  ) +
  
  # 设置纵轴显示为百分比
  scale_y_continuous(
    labels = scales::percent_format()
  ) +
  
  # 设置标题和坐标轴名称
  labs(
    x = "Drosophila species",
    y = "Proportion of sampled individuals",
    fill = "Elevation",
    title = "Elevational distributions of Drosophila species",
    subtitle = "Reproduction based on the authors' public data"
  ) +
  
  # 使用较简洁的作图主题
  theme_classic(
    base_size = 12
  ) +
  
  # 调整文字格式
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      face = "italic"
    ),
    
    plot.title = element_text(
      face = "bold",
      hjust = 0.5
    ),
    
    plot.subtitle = element_text(
      hjust = 0.5
    )
  )


# ------------------------------------------------------------
# 8. 在 RStudio 中显示图片
# ------------------------------------------------------------

print(distribution_plot)


# ------------------------------------------------------------
# 9. 创建结果文件夹
# ------------------------------------------------------------

dir.create(
  "my_output",
  showWarnings = FALSE
)


# ------------------------------------------------------------
# 10. 将图片保存为 PNG 文件
# ------------------------------------------------------------

ggsave(
  filename = "my_output/distribution_plot.png",
  plot = distribution_plot,
  width = 10,
  height = 7,
  dpi = 300
)


# ------------------------------------------------------------
# 11. 保存用于后续分析的汇总数据
# ------------------------------------------------------------

write_csv(
  distribution_summary,
  "my_output/distribution_summary.csv"
)


# ------------------------------------------------------------
# 12. 显示保存位置
# ------------------------------------------------------------

message(
  "图片已经保存到：my_output/distribution_plot.png"
)

message(
  "汇总数据已经保存到：my_output/distribution_summary.csv"
)