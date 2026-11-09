Add-Type -AssemblyName System.Drawing

function Draw-NetworkDiagram {
    param(
        [int]$Width,
        [int]$Height,
        [double]$DF,
        [int]$TotalLinks,
        [array]$Edges,
        [array]$Path,
        [int]$TotalCost,
        [string]$Subtitle,
        [string]$OutFile
    )

    $bmp = New-Object System.Drawing.Bitmap $Width, $Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::White)

    $cx = $Width / 2.0
    $cy = ($Height / 2.0) + 15.0
    $radius = [Math]::Min($Width, $Height) * 0.38

    # Calculate node positions (circular layout)
    $nodePos = @{}
    for ($i = 1; $i -le 10; $i++) {
        $angle = - [Math]::PI / 2.0 + (2.0 * [Math]::PI * ($i - 1) / 10.0)
        $x = $cx + $radius * [Math]::Cos($angle)
        $y = $cy + $radius * [Math]::Sin($angle)
        $nodePos[$i] = [System.Drawing.PointF]::new([float]$x, [float]$y)
    }

    # Edges lookup for path
    $pathEdges = @{}
    for ($k = 0; $k -lt ($Path.Count - 1); $k++) {
        $u = [Math]::Min($Path[$k], $Path[$k+1])
        $v = [Math]::Max($Path[$k], $Path[$k+1])
        $pathEdges["$u-$v"] = $true
    }

    # Draw regular edges first
    $penRegular = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(180, 195, 210), 2.2)
    $penRegular.DashCap = [System.Drawing.Drawing2D.DashCap]::Round
    
    # Draw path edges
    $penPath = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 40, 40), 4.8)
    $penPath.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $penPath.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

    # Fonts
    $fontTitle = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $fontSubtitle = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    $fontNode = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $fontWeight = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $fontLegend = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)

    # Draw lines
    foreach ($edge in $Edges) {
        $u = $edge[0]
        $v = $edge[1]
        $w = $edge[2]
        $isPath = $pathEdges.ContainsKey("$([Math]::Min($u,$v))-$([Math]::Max($u,$v))")
        $p1 = $nodePos[$u]
        $p2 = $nodePos[$v]

        if ($isPath) {
            $g.DrawLine($penPath, $p1, $p2)
        } else {
            $g.DrawLine($penRegular, $p1, $p2)
        }
    }

    # Draw edge weight labels
    $brushLabelBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(250, 252, 255))
    $penLabelBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(200, 215, 230), 1.0)
    $brushWeightText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 50, 70))
    $brushWeightPathText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(180, 20, 20))

    foreach ($edge in $Edges) {
        $u = $edge[0]
        $v = $edge[1]
        $w = $edge[2]
        $isPath = $pathEdges.ContainsKey("$([Math]::Min($u,$v))-$([Math]::Max($u,$v))")
        $p1 = $nodePos[$u]
        $p2 = $nodePos[$v]

        # Label position (biased slightly toward center to prevent edge overlap)
        $midX = ($p1.X + $p2.X) / 2.0
        $midY = ($p1.Y + $p2.Y) / 2.0
        $offX = ($cx - $midX) * 0.12
        $offY = ($cy - $midY) * 0.12
        $lx = $midX + $offX
        $ly = $midY + $offY

        $wStr = "$w"
        $sz = $g.MeasureString($wStr, $fontWeight)
        $rect = [System.Drawing.RectangleF]::new($lx - $sz.Width/2 - 3, $ly - $sz.Height/2 - 1, $sz.Width + 6, $sz.Height + 2)

        $g.FillRectangle($brushLabelBg, $rect)
        $g.DrawRectangle($penLabelBorder, $rect.X, $rect.Y, $rect.Width, $rect.Height)

        $bText = if ($isPath) { $brushWeightPathText } else { $brushWeightText }
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = [System.Drawing.StringAlignment]::Center
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $g.DrawString($wStr, $fontWeight, $bText, $lx, $ly, $sf)
    }

    # Draw nodes
    $nodeRadius = 20.0
    $penNodeBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(35, 45, 60), 2.0)
    $brushText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)

    for ($i = 1; $i -le 10; $i++) {
        $pt = $nodePos[$i]
        $rect = [System.Drawing.RectangleF]::new($pt.X - $nodeRadius, $pt.Y - $nodeRadius, $nodeRadius*2, $nodeRadius*2)

        # Color coding
        if ($i -eq 1) {
            # Source: Vibrant Emerald
            $brushNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 167, 69))
        } elseif ($i -eq 10) {
            # Destination: Crimson
            $brushNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 53, 69))
        } elseif ($Path -contains $i) {
            # Intermediate path node: Amber Orange
            $brushNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(243, 156, 18))
        } else {
            # Standard node: Classic Dodger Blue
            $brushNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(41, 128, 185))
        }

        $g.FillEllipse($brushNode, $rect)
        $g.DrawEllipse($penNodeBorder, $rect)

        $sfNode = New-Object System.Drawing.StringFormat
        $sfNode.Alignment = [System.Drawing.StringAlignment]::Center
        $sfNode.LineAlignment = [System.Drawing.StringAlignment]::Center
        $g.DrawString("$i", $fontNode, $brushText, $pt.X, $pt.Y, $sfNode)
        $brushNode.Dispose()
    }

    # Title & Subtitle
    $brushTitle = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(20, 30, 45))
    $brushSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 85, 105))
    $sfHeader = New-Object System.Drawing.StringFormat
    $sfHeader.Alignment = [System.Drawing.StringAlignment]::Center

    $titleStr = "Random Network Topology (n = 10, DF = $DF, Total Links l = $TotalLinks)"
    $pathStr = ($Path -join " -> ")
    $subStr = "Shortest Path (Node 1 -> Node 10): $pathStr   |   Total Cost = $TotalCost"
    if ($Subtitle -ne "") {
        $subStr = "$Subtitle`n$subStr"
    }

    $g.DrawString($titleStr, $fontTitle, $brushTitle, $cx, 16, $sfHeader)
    $g.DrawString($subStr, $fontSubtitle, $brushSub, $cx, 48, $sfHeader)

    # Legend Box in bottom left
    $legX = 25.0
    $legY = $Height - 125.0
    $legW = 260.0
    $legH = 105.0
    $rectLeg = [System.Drawing.RectangleF]::new($legX, $legY, $legW, $legH)
    $brushLegBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 248, 252))
    $penLegBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(210, 225, 240), 1.2)
    $g.FillRectangle($brushLegBg, $rectLeg)
    $g.DrawRectangle($penLegBorder, $rectLeg.X, $rectLeg.Y, $rectLeg.Width, $rectLeg.Height)

    $brushLegText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 50, 65))
    
    # Legend items
    $items = @(
        @{ Color = [System.Drawing.Color]::FromArgb(40, 167, 69); Text = "Source Node (Node 1)"; Type = "Circle" },
        @{ Color = [System.Drawing.Color]::FromArgb(220, 53, 69); Text = "Destination Node (Node 10)"; Type = "Circle" },
        @{ Color = [System.Drawing.Color]::FromArgb(243, 156, 18); Text = "Shortest Path Node"; Type = "Circle" },
        @{ Color = [System.Drawing.Color]::FromArgb(220, 40, 40); Text = "Shortest Path Edge"; Type = "Line" },
        @{ Color = [System.Drawing.Color]::FromArgb(180, 195, 210); Text = "Network Link"; Type = "Line" }
    )

    $currY = $legY + 8
    foreach ($it in $items) {
        if ($it.Type -eq "Circle") {
            $br = New-Object System.Drawing.SolidBrush($it.Color)
            $g.FillEllipse($br, [float]($legX + 10), [float]($currY + 2), 12.0, 12.0)
            $g.DrawEllipse($penNodeBorder, [float]($legX + 10), [float]($currY + 2), 12.0, 12.0)
            $br.Dispose()
        } else {
            $pn = New-Object System.Drawing.Pen($it.Color, 3.0)
            $g.DrawLine($pn, [float]($legX + 8), [float]($currY + 8), [float]($legX + 24), [float]($currY + 8))
            $pn.Dispose()
        }
        $g.DrawString($it.Text, $fontLegend, $brushLegText, [float]($legX + 32), [float]$currY)
        $currY += 19
    }

    $bmp.Save($OutFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $g.Dispose()
    Write-Host "Saved: $OutFile"
}

# 1. MST (DF = 1.0, 9 Links)
$mst_edges = @(
    @(1, 3, 12),
    @(1, 6, 5),
    @(2, 8, 14),
    @(4, 6, 2),
    @(4, 9, 12),
    @(5, 7, 8),
    @(6, 7, 4),
    @(7, 10, 16),
    @(8, 10, 4)
)
$path_10 = @(1, 6, 7, 10)
Draw-NetworkDiagram -Width 950 -Height 700 -DF 1.0 -TotalLinks 9 -Edges $mst_edges -Path $path_10 -TotalCost 25 -Subtitle "Backbone Topology: Minimum Spanning Tree (MST)" -OutFile "network_DF_1.0_MST.png"

# 2. Densified (DF = 1.5, 14 Links)
$extra_5 = @(
    @(7, 9, 15),
    @(3, 10, 7),
    @(3, 6, 7),
    @(2, 6, 14),
    @(5, 10, 5)
)
$edges_15 = $mst_edges + $extra_5
$path_15 = @(1, 3, 10)
Draw-NetworkDiagram -Width 950 -Height 700 -DF 1.5 -TotalLinks 14 -Edges $edges_15 -Path $path_15 -TotalCost 19 -Subtitle "Densified Topology with 5 Additional Cross Links" -OutFile "network_DF_1.5.png"

# 3. Comparative 3-panel figure
function Draw-ComparisonPanel {
    param(
        [int]$Width,
        [int]$Height,
        [string]$OutFile
    )

    $bmp = New-Object System.Drawing.Bitmap $Width, $Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::White)

    $fontMainTitle = New-Object System.Drawing.Font("Segoe UI", 17, [System.Drawing.FontStyle]::Bold)
    $fontPanelTitle = New-Object System.Drawing.Font("Segoe UI", 12.5, [System.Drawing.FontStyle]::Bold)
    $fontPanelSub = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $fontNode = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
    $fontWeight = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)

    $brushTitle = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(20, 30, 45))
    $brushSub = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(60, 75, 95))
    $sfCenter = New-Object System.Drawing.StringFormat
    $sfCenter.Alignment = [System.Drawing.StringAlignment]::Center

    # Main Banner
    $g.DrawString("Density Factor (DF) Comparison: Network Densification & Shortest Path Optimization", $fontMainTitle, $brushTitle, ($Width / 2.0), 15, $sfCenter)

    $extra_4 = @(
        @(1, 4, 6),
        @(6, 8, 15),
        @(1, 8, 13),
        @(2, 7, 9)
    )
    $edges_20 = $edges_15 + $extra_4
    $path_20 = @(1, 8, 10)

    $panels = @(
        @{ DF = 1.0; Links = 9;  Edges = $mst_edges; Path = $path_10; Cost = 25; Sub = "MST Backbone" },
        @{ DF = 1.5; Links = 14; Edges = $edges_15;  Path = $path_15; Cost = 19; Sub = "Moderate Density" },
        @{ DF = 2.0; Links = 18; Edges = $edges_20;  Path = $path_20; Cost = 17; Sub = "High Density" }
    )

    $panelWidth = $Width / 3.0
    $panelRadius = $panelWidth * 0.34
    $penRegular = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(185, 198, 212), 1.8)
    $penPath = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 40, 40), 3.8)
    $penNodeBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(35, 45, 60), 1.5)
    $brushText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $brushLabelBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(250, 252, 255))
    $penLabelBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(205, 218, 230), 0.8)
    $brushWeightText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(45, 55, 75))
    $brushWeightPathText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(190, 25, 25))

    for ($pIdx = 0; $pIdx -lt 3; $pIdx++) {
        $p = $panels[$pIdx]
        $pcx = ($pIdx * $panelWidth) + ($panelWidth / 2.0)
        $pcy = ($Height / 2.0) + 30.0

        # Subplot header
        $g.DrawString("DF = $($p.DF) ($($p.Sub))", $fontPanelTitle, $brushTitle, $pcx, 62, $sfCenter)
        $pStr = ($p.Path -join " -> ")
        $g.DrawString("Links l = $($p.Links)  |  Path: $pStr  |  Cost = $($p.Cost)", $fontPanelSub, $brushSub, $pcx, 88, $sfCenter)

        # Node coordinates
        $nodePos = @{}
        for ($i = 1; $i -le 10; $i++) {
            $angle = - [Math]::PI / 2.0 + (2.0 * [Math]::PI * ($i - 1) / 10.0)
            $x = $pcx + $panelRadius * [Math]::Cos($angle)
            $y = $pcy + $panelRadius * [Math]::Sin($angle)
            $nodePos[$i] = [System.Drawing.PointF]::new([float]$x, [float]$y)
        }

        # Path lookup
        $pEdges = @{}
        for ($k = 0; $k -lt ($p.Path.Count - 1); $k++) {
            $u = [Math]::Min($p.Path[$k], $p.Path[$k+1])
            $v = [Math]::Max($p.Path[$k], $p.Path[$k+1])
            $pEdges["$u-$v"] = $true
        }

        # Edges
        foreach ($edge in $p.Edges) {
            $u = $edge[0]
            $v = $edge[1]
            $isPath = $pEdges.ContainsKey("$([Math]::Min($u,$v))-$([Math]::Max($u,$v))")
            $p1 = $nodePos[$u]
            $p2 = $nodePos[$v]
            if ($isPath) {
                $g.DrawLine($penPath, $p1, $p2)
            } else {
                $g.DrawLine($penRegular, $p1, $p2)
            }
        }

        # Weights
        foreach ($edge in $p.Edges) {
            $u = $edge[0]
            $v = $edge[1]
            $w = $edge[2]
            $isPath = $pEdges.ContainsKey("$([Math]::Min($u,$v))-$([Math]::Max($u,$v))")
            $p1 = $nodePos[$u]
            $p2 = $nodePos[$v]
            $midX = ($p1.X + $p2.X) / 2.0
            $midY = ($p1.Y + $p2.Y) / 2.0
            $lx = $midX + ($pcx - $midX) * 0.12
            $ly = $midY + ($pcy - $midY) * 0.12

            $wStr = "$w"
            $sz = $g.MeasureString($wStr, $fontWeight)
            $rect = [System.Drawing.RectangleF]::new($lx - $sz.Width/2 - 2, $ly - $sz.Height/2, $sz.Width + 4, $sz.Height)
            $g.FillRectangle($brushLabelBg, $rect)
            $g.DrawRectangle($penLabelBorder, $rect.X, $rect.Y, $rect.Width, $rect.Height)

            $bText = if ($isPath) { $brushWeightPathText } else { $brushWeightText }
            $sf = New-Object System.Drawing.StringFormat
            $sf.Alignment = [System.Drawing.StringAlignment]::Center
            $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
            $g.DrawString($wStr, $fontWeight, $bText, $lx, $ly, $sf)
        }

        # Nodes
        $nRad = 16.0
        for ($i = 1; $i -le 10; $i++) {
            $pt = $nodePos[$i]
            $rect = [System.Drawing.RectangleF]::new($pt.X - $nRad, $pt.Y - $nRad, $nRad*2, $nRad*2)
            if ($i -eq 1) {
                $bNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 167, 69))
            } elseif ($i -eq 10) {
                $bNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 53, 69))
            } elseif ($p.Path -contains $i) {
                $bNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(243, 156, 18))
            } else {
                $bNode = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(41, 128, 185))
            }

            $g.FillEllipse($bNode, $rect)
            $g.DrawEllipse($penNodeBorder, $rect)

            $sfN = New-Object System.Drawing.StringFormat
            $sfN.Alignment = [System.Drawing.StringAlignment]::Center
            $sfN.LineAlignment = [System.Drawing.StringAlignment]::Center
            $g.DrawString("$i", $fontNode, $brushText, $pt.X, $pt.Y, $sfN)
            $bNode.Dispose()
        }

        # Divider line between subplots
        if ($pIdx -lt 2) {
            $divX = ($pIdx + 1) * $panelWidth
            $penDiv = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 235, 242), 1.5)
            $g.DrawLine($penDiv, [float]$divX, 60.0, [float]$divX, [float]($Height - 30.0))
            $penDiv.Dispose()
        }
    }

    $bmp.Save($OutFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $g.Dispose()
    Write-Host "Saved: $OutFile"
}

Draw-ComparisonPanel -Width 1600 -Height 580 -OutFile "network_comparison_DF1_DF15_DF2.png"

