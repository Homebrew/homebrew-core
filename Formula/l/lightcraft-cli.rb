class LightcraftCli < Formula
  desc "Headless LightCraft CLI and MCP server to develop and export photos"
  homepage "https://getartcraft.com/apps/lightcraft"
  url "https://github.com/storytold/lightcraft/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "529fdfbfef1fdcce15e17ab30b82c6706dabca91b674a79a7aece9de0b5bf176"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/lightcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e00fd4f13ca39ecaed93f0f0d10bd81e4171f117022b866f07312f37fcb62b9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c13c20feede5463adf14b6ee695fec56d1a907bf63512b7ec514ba59ea10d08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1792a1372ed83e6c12853a1f50a3f6c6ed3eac0aadf35db4ee9ec76783935e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e52d2f78b9a556a43aa93838cbaf9dfefe141c016e4ce3b36aaa0d266faaed39"
    sha256 cellar: :any,                 arm64_linux:       "e5b9ffb6bef691135f39d73e6453653d17a391fa504fd7de1e19f8f257bf6b75"
    sha256 cellar: :any,                 x86_64_linux:      "dd10cccc10295bd9aecec85a261fb49120afb2cfcaefd71bfbd62da4f5e654cb"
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
