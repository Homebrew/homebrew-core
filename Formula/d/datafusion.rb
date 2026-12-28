class Datafusion < Formula
  desc "Apache Arrow DataFusion and Ballista query engines"
  homepage "https://arrow.apache.org/datafusion"
  url "https://www.apache.org/dyn/closer.lua?path=datafusion/datafusion-56.1.0/apache-datafusion-56.1.0.tar.gz"
  mirror "https://archive.apache.org/dist/datafusion/datafusion-56.1.0/apache-datafusion-56.1.0.tar.gz"
  sha256 "00b0bc05e720d50db42a4e6281c9526abe1dc0c4e89888372f401ef793ced39a"
  license "Apache-2.0"
  head "https://github.com/apache/datafusion.git", branch: "main"

  bottle do
    manifest_sha256 "85b616017016cbf43b06add86867d8c7202c15fdbcfb56282a4192183037deee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3c73a465a4a63c696311cb70162ed01c94a722f74a9400444c09fbceef3c16fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e8c866a1da935783efb4c065bddb2ff836000002f1d285a04f7af5f81b02e72"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c64a207fcc232776ae2fd8a28621751361ac9a5b4a61707108234638318b9d93"
    sha256 cellar: :any,                 arm64_linux:       "784d00c4c359b74b103bb92cdfc8a5aaaacd0cf9723f5a22e5e78aa7e36ab341"
    sha256 cellar: :any,                 x86_64_linux:      "b1728bdfd67f7221d6a920a0c247db7067fc896603837643017b10de362d5f72"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Avoid OOM on GitHub runners
    inreplace "Cargo.toml", /^lto = true$/, 'lto = "thin"' if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    system "cargo", "install", *std_cargo_args(path: "datafusion-cli")
  end

  test do
    (testpath/"datafusion_test.sql").write <<~SQL
      select 1+2 as n;
    SQL
    assert_equal "[{\"n\":3}]", shell_output("#{bin}/datafusion-cli -q --format json -f datafusion_test.sql").strip
  end
end
