class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.0.3/pup_3.0.3_source.tar.gz"
  sha256 "991c391ff0956edbff1164411666fc91e2f5e3e19ea93114daf68a04073368a2"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "02d22c5cc4d377c76bb4486820f63387e398cc156a4c76570619ef577a5e0002"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37f06a763ef30083f63db17aa9ceacdbea170689f50eeafd8203006827fb8841"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "835600e18df1ae23c9afc83a21530e3ac87de12ae48b5d3ddca25257a7778fec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f398ad8fa243adc263609d7314d76b1e887d0639695277ac0ab36dc8aab9fd67"
    sha256 cellar: :any,                 arm64_linux:       "9381db86835fcf4e5fc35257b46b190ed0b68d77662051498f7783881a34ce74"
    sha256 cellar: :any,                 x86_64_linux:      "99495a706c603e6b6f708a4a0481ce7d51268f373cc9f1838f136743f48bc152"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
