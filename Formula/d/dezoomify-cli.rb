class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.5.tar.gz"
  sha256 "7baff45fdf616d2fcc742affa259a3072ebb4f3551151e82ca1a7acd0eb49f57"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "53b367cd54e6b572a114c817998216f25cfef39f33c6972015afce08d4ad44de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a73b72635163cb763d8a871bd437ea5c36eca4cfc1dbd7f3dea328295c2619fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "606bd14baa162c4979b6711e3bb6d6365f5ba7f7fd19166c33160a9311bce906"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "45e192f91a221f0c9d4815b5571e2f1508cd4efd1e84d0df512207d15c88f49c"
    sha256 cellar: :any,                 arm64_linux:       "6a1bfb67fc33909744db6d6ec65e8ef42313f36a81fee8860b0fac1abd589c3d"
    sha256 cellar: :any,                 x86_64_linux:      "be4c90c493505a7873095ef2cf11e93db521e5735c1bb3441a5a47bc469aad17"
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
