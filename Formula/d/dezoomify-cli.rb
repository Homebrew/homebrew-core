class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.16.tar.gz"
  sha256 "6231ba57d87d0e7119983b3da6360459c7451e1a42430b5c46bdaf77010cf459"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "cccaff985fc29b15fb4cd3656915d8b275837a248fe3b3a3fe31b95de320bc59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e69673d0722df7aec3b12796c410866a56ec922935245cf2b4b3633591729291"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3e503459e6f1caaa2c915e80cdf2fb0ab6474143633ca89d75d73d7f28125e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ff64680a48012e9e4ae4d93dea3b4e66578440508b909316337689648c7ee19"
    sha256 cellar: :any,                 arm64_linux:       "a1826d56c792bef856d9a150b2a52289f3098352fbb3be382ed93a3020dcb660"
    sha256 cellar: :any,                 x86_64_linux:      "4eec24e6c88a12d0319f351733af0d9d0ca23039ce821274f114d1c415890ea7"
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
