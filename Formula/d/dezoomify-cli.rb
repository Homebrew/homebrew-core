class DezoomifyCli < Formula
  desc "Download zoomable images from museum websites, image galleries, and map viewers"
  homepage "https://dezoomify.ophir.dev"
  url "https://github.com/dezoomify/dezoomify/archive/refs/tags/26.12.1.tar.gz"
  sha256 "ee4c97c631123d68c344f9f7b9d619d9e913b12a86c742d2ef75056c091479ae"
  license "GPL-3.0-or-later"
  head "https://github.com/dezoomify/dezoomify.git", branch: "main"

  bottle do
    manifest_sha256 "d1bb00269007a9842de28e8be68d92cd5629e30c32227eb7c11c1cdd4422b675"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40f9dfc3c7aa1583f924f8814e72cd70c66a988b104a20c7355c976f0fe85273"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27a25482035913c583f49e67322d9cee26a95d908e2af660529c7d336a55adac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cf526064dab0d8a6feb7fd09c7fdc7e9d5afa03bddc1a19eb3a7c8ade7fc1d3"
    sha256 cellar: :any,                 arm64_linux:       "01d62da016385cec1b24a9872d0bc7b49d717df092cbcd9ddcb8887be770f18c"
    sha256 cellar: :any,                 x86_64_linux:      "4823b60ca8dd1ba280848bf1cc673a3d27f1815754fe9b74bb0368c236cbeacf"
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
