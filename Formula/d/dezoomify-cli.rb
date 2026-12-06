class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.6.tar.gz"
  sha256 "9442e584fccd94318f8193c9c60cc3c17e4e33f80097fd20efed061a3b16718d"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "c7aefe756e43fa1378b8f31c3f2bd3c7cc19484616d452fe3a96bbb427235c03"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00a88280a31a2f1dd41269c19b3371ef94ab896808dc05706da18784635b8076"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc8accd5eb1c1b7b6bf04bdc2531bc01b44558a3463566e5ebacb20008855770"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cead4937c1bcab9c200e9d99b715bbf838fa98180b4f62c5487a0599d0e7854"
    sha256 cellar: :any,                 arm64_linux:       "8cb182093794557774276d3830cf534c237c0beef6c12882adb4442cf41536d9"
    sha256 cellar: :any,                 x86_64_linux:      "75f737d64736eaa29e5f7d0350589c311dd549830bef9f1b3d5e9c4341806940"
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
