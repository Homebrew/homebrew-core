class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.8.tar.gz"
  sha256 "8cb7c7fca29bfd303884d0eca79def88fb87b2a6084d2fabc201eb0007ba01a2"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "6210ffb8fa7ed0fc693a9b43a9670fe099697906fb3b49b35b62691115718e20"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd8512cdd9fa6940728bf9c2e50d2142ffdc0dd91949a728a794009b29940920"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bdab25a8ebcfb73dacdcb7e5941f4eda9bad2df47c070f51ab2eb8da1b868d37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53e0d8644a9910f888731de3ade24401f5375e5fc1ac7deeda62bf78208deb8a"
    sha256 cellar: :any,                 arm64_linux:       "21440baaf0b596044c7f4b141e1036117fdacf9af2fe0986edaedf7ed4984d56"
    sha256 cellar: :any,                 x86_64_linux:      "80d18d5a8bf9297844e616eb4317df7c2f3866e3660593d942afb2bbe86afa0e"
  end

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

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
