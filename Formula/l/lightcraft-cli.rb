class LightcraftCli < Formula
  desc "Headless LightCraft CLI and MCP server to develop and export photos"
  homepage "https://getartcraft.com/apps/lightcraft"
  url "https://github.com/storytold/lightcraft/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "4ae4a80baf282625d076e82cc72b279f1ea78073e030ee9f497dd95f89144c06"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/lightcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "20b6d2238f1f909cbbd261f8aaa001d69c32f879bdf4a595f169b2eb99534b02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "523b83edc5b079d9a0fd0933d0db83430b2caf5e4ea41067f8820e20e6449b91"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "253f267dea5fdf6efe6577a258cd306f21982d2c4f8a5b812e0265bfeee9d126"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "110f1924b2d2c140b5ab5816468c05d398db8b10b062c6aef109e48adcff9ae4"
    sha256 cellar: :any,                 arm64_linux:       "2a2e5b16b9584d3ea83031ec6c8df011df133a6a7304e675d624e497fc8bbc43"
    sha256 cellar: :any,                 x86_64_linux:      "3140a281b17f37d2626a851bf9a8df566aae9359dd95f3149d7d79c6b7f44796"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/lightcraft-cli", features: "heif")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lightcraft-cli --version")

    system bin/"lightcraft-cli", "synth-merge", "hdr", "-o", testpath
    merge = JSON.parse(shell_output("#{bin}/lightcraft-cli merge hdr bracket-0.dng bracket-1.dng bracket-2.dng"))
    assert_equal [1800, 1200], [merge["width"], merge["height"]]
    assert_equal [-2, 0, 2], merge["evExif"].map(&:round)

    system bin/"lightcraft-cli", "render", "bracket-0-HDR.dng", "-o", "test.png",
           "--set", "light.exposure=0.5", "--size", "120"
    png = (testpath/"test.png").binread(24)
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [120, 80], png[16, 8].unpack("NN")
  end
end
