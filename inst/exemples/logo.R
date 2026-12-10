library(fondcarto); library(grid)
n <- 600; set.seed(11)
bruit <- function(k) { g <- matrix(rnorm((k + 1)^2), k + 1); r <- terra::rast(g); terra::ext(r) <- c(0, 1, 0, 1)
  t <- terra::rast(nrows = n, ncols = n, extent = terra::ext(0, 1, 0, 1)); terra::values(terra::resample(r, t, "cubic"), mat = FALSE) }
z <- 0; for (k in c(3, 6, 12, 24, 48, 96)) z <- z + bruit(k) / k^0.9
z <- matrix(z, n, n, byrow = TRUE)
x <- seq(0, 1, length.out = n); X <- matrix(x, n, n, byrow = TRUE); Y <- matrix(rev(x), n, n)
riv <- function(y) 0.58 + 0.12 * (y - .5) + 0.05 * sin(y * 9)
z <- abs(z) ; z <- z * (1 - exp(-((X - riv(Y))^2) / 0.004)) + 0.6 * Y
z <- 3000 * (z - min(z)) / diff(range(z))
r <- terra::rast(z, extent = terra::ext(0, 30000, 0, 30000), crs = "EPSG:2154")
omb <- fondcarto::ombrage(r, exag = 1.5)
pal <- palette_altitude(200)
v <- terra::values(r, mat = FALSE); o <- terra::values(omb, mat = FALSE); o[is.na(o)] <- 0.7
i <- pmin(pmax(round((v - min(v)) / diff(range(v)) * 199) + 1, 1), 200)
rgbv <- col2rgb(pal[i]) / 255; lum <- 0.35 + 0.75 * o^0.9
img <- matrix(rgb(pmin(rgbv[1, ] * lum, 1), pmin(rgbv[2, ] * lum, 1), pmin(rgbv[3, ] * lum, 1)), n, n, byrow = TRUE)
th <- seq(30, 390, by = 60) * pi / 180
hx <- 0.5 + 0.48 * cos(th); hy <- 0.5 + 0.48 * sin(th)

png(commandArgs(TRUE)[1], width = 600, height = 695, bg = "transparent", res = 150, type = "cairo")
grid.newpage()
pushViewport(viewport(width = unit(1, "snpc"), height = unit(1, "snpc")))
grid.polygon(hx, hy, gp = gpar(fill = "white", col = NA))
pushViewport(viewport(clip = polygonGrob(hx, hy)))
grid.raster(img, width = 1, height = 1, interpolate = TRUE)
# courbes de niveau
cl <- contourLines(x, x, t(z[n:1, ]), nlevels = 14)
for (c in cl) grid.lines(c$x, c$y, gp = gpar(col = adjustcolor("#6B4F2A", 0.35), lwd = 0.6))
yy <- seq(0, 1, length.out = 200)
grid.lines(riv(yy), yy, gp = gpar(col = "#2C6FB5", lwd = 3.2, lineend = "round"))
# texte avec halo blanc : « fond » léger, « carto » gras
halo <- function(lab, x, y, col, ...) {
  for (a in seq(0, 2 * pi, length.out = 32)) grid.text(lab, x + 0.007 * cos(a), y + 0.007 * sin(a),
                                                     gp = gpar(col = "white", ...), just = "left")
  grid.text(lab, x, y, gp = gpar(col = col, ...), just = "left")
}
ty <- 0.33
w1 <- convertWidth(grobWidth(textGrob("fond", gp = gpar(fontfamily = "Inter Light", fontsize = 31))), "npc", TRUE)
w2 <- convertWidth(grobWidth(textGrob("carto", gp = gpar(fontfamily = "Inter", fontface = "bold", fontsize = 31))), "npc", TRUE)
x0 <- 0.5 - (w1 + w2) / 2
halo("fond", x0, ty, fontfamily = "Inter Light", fontsize = 31, col = "#1F3B4D")
halo("carto", x0 + w1, ty, fontfamily = "Inter", fontface = "bold", fontsize = 31, col = "#1F3B4D")
# barre d'échelle sous le texte
bx <- x0 + 0.01; bw <- (w1 + w2 - 0.02) / 4; by <- ty - 0.075
grid.rect(bx - 0.006, by - 0.012, 4 * bw + 0.012, 0.036, just = c("left", "bottom"),
          gp = gpar(fill = "white", col = NA))
for (k in 0:3) grid.rect(bx + k * bw, by, bw, 0.012, just = c("left", "bottom"),
                         gp = gpar(fill = c("#1F3B4D", "white")[k %% 2 + 1], col = "#1F3B4D", lwd = 1))
popViewport()
grid.polygon(hx, hy, gp = gpar(fill = NA, col = "#1F3B4D", lwd = 7))
dev.off()
