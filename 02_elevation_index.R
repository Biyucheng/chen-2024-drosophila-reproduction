# ============================================================
# Chen et al. (2024) 果蝇海拔分布指数分析
#
# 目的：
# 将低、中、高海拔分别赋值为 0、0.5、1，
# 计算每个物种的平均海拔分布指数。
# ============================================================


# 1. 加载工具
library(tidyverse)


# 2. 读取上一阶段生成的汇总数据
distribution_summary <- read_csv(
  "my_output/distribution_summary.csv",
  show_col_types = FALSE
)


# 检查数据
head(distribution_summary)


# 3. 为三种海拔赋予数值
#
# Low    = 0
# Medium = 0.5
# High   = 1
#
# 指数越接近 0，说明物种越偏向低海拔；
# 指数越接近 1，说明物种越偏向高海拔。

elevation_index <- distribution_summary %>%
  
  mutate(
    ElevationScore = case_when(
      Elevation == "Low"    ~ 0,
      Elevation == "Medium" ~ 0.5,
      Elevation == "High"   ~ 1,
      TRUE                  ~ NA_real_
    )
  ) %>%
  
  group_by(
    Transect,
    Host
  ) %>%
  
  summarise(
    TotalNumber = sum(Number),
    
    ElevationIndex = weighted.mean(
      ElevationScore,
      w = Number
    ),
    
    .groups = "drop"
  )


# 4. 查看计算结果
print(elevation_index)


# 5. 保存海拔分布指数表
write_csv(
  elevation_index,
  "my_output/elevation_index.csv"
)


# 6. 绘制海拔分布指数图
index_plot <- ggplot(
  elevation_index,
  aes(
    x = ElevationIndex,
    y = reorder(Host, ElevationIndex),
    color = Transect
  )
) +
  
  geom_point(
    size = 3,
    position = position_dodge(width = 0.5)
  ) +
  
  scale_x_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, 0.25)
  ) +
  
  labs(
    x = "Elevation distribution index",
    y = "Drosophila species",
    color = "Transect",
    title = "Elevational distribution indices of Drosophila species",
    subtitle = "0 = low-elevation distribution; 1 = high-elevation distribution"
  ) +
  
  theme_classic(
    base_size = 12
  ) +
  
  theme(
    axis.text.y = element_text(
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


# 显示图片
print(index_plot)


# 7. 保存图片
ggsave(
  filename = "my_output/elevation_index_plot.png",
  plot = index_plot,
  width = 9,
  height = 6,
  dpi = 300
)


# 8. 将两条样带的数据放到同一行进行比较
index_comparison <- elevation_index %>%
  
  select(
    Host,
    Transect,
    ElevationIndex
  ) %>%
  
  pivot_wider(
    names_from = Transect,
    values_from = ElevationIndex
  )


print(index_comparison)


# 9. 如果数据中正好有两条样带，
# 计算两条样带海拔指数的相关系数

transect_columns <- setdiff(
  names(index_comparison),
  "Host"
)


if (length(transect_columns) == 2) {
  
  correlation_result <- cor(
    index_comparison[[transect_columns[1]]],
    index_comparison[[transect_columns[2]]],
    use = "complete.obs"
  )
  
  message(
    "两条样带海拔分布指数的相关系数为：",
    round(correlation_result, 3)
  )
}


message(
  "分析完成，结果保存在 my_output 文件夹中。"
)
# ------------------------------------------------------------
# 10. Pearson相关性检验
# ------------------------------------------------------------

correlation_test <- cor.test(
  index_comparison[[transect_columns[1]]],
  index_comparison[[transect_columns[2]]],
  method = "pearson"
)

print(correlation_test)


# ------------------------------------------------------------
# 11. 样本量敏感性分析
#
# 只保留在两条样带中都至少采集到10只的物种
# ------------------------------------------------------------

sensitivity_data <- elevation_index %>%
  
  filter(TotalNumber >= 10) %>%
  
  select(
    Host,
    Transect,
    ElevationIndex
  ) %>%
  
  pivot_wider(
    names_from = Transect,
    values_from = ElevationIndex
  ) %>%
  
  drop_na()


print(sensitivity_data)


sensitivity_test <- cor.test(
  sensitivity_data$Kirrama,
  sensitivity_data$Paluma,
  method = "pearson"
)


print(sensitivity_test)


# 保存敏感性分析所使用的数据
write_csv(
  sensitivity_data,
  "my_output/sensitivity_analysis.csv"
)