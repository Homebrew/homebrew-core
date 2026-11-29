class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.11.29.tar.gz"
  sha256 "688d4c464c436a0a605a07182fd58652fff93a5038b11cb9fecb74a36133e7b1"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "64f244b9280e7181607305d1d52891e48b8de3b40a85771483848f62074d29a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acf52222bbc2e66bded813fe6775116910cf34dde1cfc5a4e2f6ae6aedc37e28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a3cf5908164e070236c3eabc778a567850ccb448588689fadb8a3e07c438cf9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86575e118c3c7a88193d45d7b44aded8c3ded4ab57e203654ef46825012bc7a9"
    sha256 cellar: :any,                 arm64_linux:       "97edef7da6b21a3fbd61b583bda8d5fbbf32813bd13f20bf79183120b9d218ec"
    sha256 cellar: :any,                 x86_64_linux:      "bad74307be5b1e124335376eefe3bb6b0f5455aeb70b296d97df9e640a8fa9b6"
  end

  depends_on "node" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build

  on_intel do
    depends_on "nasm" => :build
  end

  allow_network_access! :test

  def fetch
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cli")
  end

  test do
    (testpath/"tiles.yaml").write <<~YAML
      url_template: "https://cdn.jsdelivr.net/gh/lovasoa/dezoomify-rs@v2.11.2/testdata/generic/map_{{x}}_{{y}}.jpg"
      x_template: "x * tile_size"
      y_template: "y * tile_size"
      variables:
        - { name: x, from: 0, to: 1 } # Image width, in tiles
        - { name: y, from: 0, to: 1 } # Image height, in tiles
        - { name: tile_size, value: 256 }
      title: "testtile"
    YAML
    dezoom_out = shell_output("#{bin}/dezoomify-cli tiles.yaml testtile.png 2>&1")
    assert_match "saved testtile.png", dezoom_out
    png = (testpath/"testtile.png").binread(24)
    assert_equal "\x89PNG\r\n\x1A\n\0\0\0\rIHDR".b, png[0, 16]
    assert_equal [512, 512], png[16, 8].unpack("NN")
  end
end
