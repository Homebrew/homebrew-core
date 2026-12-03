class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.3.tar.gz"
  sha256 "8f63bdd188932e252793497e99b564e80c7ca3a52d1c8c21cef570692416c17c"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "1d5f3aa700464afbe51921b44ac90210ad8d1f543db194d80e235684cdf3d944"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "441ac8364b1b8a093c762eba79074b399d6f5ef640b73751599d0cca7f2cdabc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed502dc17ec217030987411212e511820c426285ad5efb9d0a3ff55854939301"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d71af6bd6c472abdb5d2443b5f1fb5f85853f06e2586f01e9a33319b0418236c"
    sha256 cellar: :any,                 arm64_linux:       "c87620b613938e50bb5acbb7ab70abc215d69950b631285ba47918d6dd5b20a5"
    sha256 cellar: :any,                 x86_64_linux:      "0d017530ea1a1522bf1b682917f0f206f95279ecab808c617472feedf380caa3"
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
