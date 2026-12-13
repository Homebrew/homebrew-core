class GridcraftCli < Formula
  desc "Headless GridCraft CLI and MCP server to inspect, convert and script workbooks"
  homepage "https://getartcraft.com/apps/gridcraft"
  url "https://github.com/storytold/gridcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "5c1c5799716c3bd0ce7f4962329e7a750a1810fc2f60d0ee662960203d9b2b1a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/gridcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8900c10606f02d16310fd3b1921d67bce7923cd16c8257aa300c44a848dcad02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92a252469eb21cf2cdbb38b3882537a68cbb76726e1402d1ad540415aba76746"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "466d490b2b8f1cd23084fdbd7963ae6557de729236bd94e439cafeb1a95ce34f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "499bf6dd03c351bbaf4bc7621f4c815ac737dbfcd53d9be889a1c3b5df508553"
    sha256 cellar: :any,                 arm64_linux:       "9196e93d535f8e71c23fb4bbebee05ab62bf9fd81a77f6edd01a5e887874946c"
    sha256 cellar: :any,                 x86_64_linux:      "65624ebf745af3c0d0a6204014ca5b1b5ca7b892564aa9f90ac1301ab68b30d7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/gridcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gridcraft-cli --version")

    (testpath/"steps.txt").write <<~EOS
      cell.set={"cell":"A1","input":"Apples"}
      cell.set={"cell":"B1","input":"3"}
      cell.set={"cell":"A2","input":"Pears"}
      cell.set={"cell":"B2","input":"4"}
      cell.set={"cell":"B3","input":"=SUM(B1:B2)"}
    EOS
    system bin/"gridcraft-cli", "run", "--script", "steps.txt", "--out", "test.xlsx", "--quiet"

    info = JSON.parse(shell_output("#{bin}/gridcraft-cli info test.xlsx --json"))
    assert_equal "A1:B3", info["sheets"].first["usedRange"]
    assert_equal "14", shell_output("#{bin}/gridcraft-cli eval '=B3*2' --in test.xlsx").chomp

    system bin/"gridcraft-cli", "convert", "test.xlsx", "test.csv"
    assert_equal "Apples,3\r\nPears,4\r\n,7\r\n", (testpath/"test.csv").read
  end
end
