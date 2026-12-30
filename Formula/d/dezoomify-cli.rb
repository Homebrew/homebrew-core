class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.16.tar.gz"
  sha256 "6231ba57d87d0e7119983b3da6360459c7451e1a42430b5c46bdaf77010cf459"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "591ed92c428ecea8d69c99ba20fd24f40de4908b116c7177fad2e0c23eb9b18e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "759ac84f5c52e08128f03a6cb53bc803e31bc46bffc292207fd76c61e9ff4b7a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "819eb47a4633b98952037cb8602896d678ff33ec98779296e30cbff1dae4b1d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d757cd498c9f45f6fce0362c9e0b13fe5e9632291c191f59f35f57406e20081"
    sha256 cellar: :any,                 arm64_linux:       "e3863ec8ac856e49c79bae4f2eb324a480ee6581c2d616252fef9151958e0de4"
    sha256 cellar: :any,                 x86_64_linux:      "000c92dfc867bdce47944e4d7dd76af49662de0404f9068ca78678dbdb8deafb"
  end

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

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
