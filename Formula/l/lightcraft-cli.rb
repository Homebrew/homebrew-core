class LightcraftCli < Formula
  desc "Headless LightCraft CLI and MCP server to develop and export photos"
  homepage "https://getartcraft.com/apps/lightcraft"
  url "https://github.com/storytold/lightcraft/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "9dbc3c33a7ee005349dfc3586b65fe72f1a86a4774514f113800e8455a2b533a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/lightcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ee2fb60728b7d4a51d93f67f6d2927f14648465004fd5cbef0399dfdbb38c18f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13ffbabad09f9298046ed79326eb79f34eff6c6000cd388c582a3e44381d3e68"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "316dcfba792cca881c18f0bfcdab45d1190eda9fa4aff38c9b59a9c43903a1d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b84e7346d6178c0daded30a40e5c504f7e9b3acc0bca370a73b41ee384cb3167"
    sha256 cellar: :any,                 arm64_linux:       "3beae2f96a24f9a2417a37698bedbb5a3763cdbc65dbed3999667c98acaea963"
    sha256 cellar: :any,                 x86_64_linux:      "4ed5cd5bcb75ad04a39586f0efa6a9c6fd12b9042b35025d199fd4479c219bf2"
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
