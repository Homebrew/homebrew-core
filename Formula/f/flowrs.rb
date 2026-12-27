class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.6.tar.gz"
  sha256 "18c262bbf4fc42dc5271ae37678fb8d17070df4eacb1e81c1716ea0038b27f74"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "99873d7e8b0addbaa978df0ed774000ad018e406ce24bb536c95eac23d6cc4ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "15f01df6d46615998c96e25027abdbddc70e665d9bdae56f088ceb93634b8133"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6c1065599d32f5403a4d2a40b6ed2aff8e281d353527f320746c51e25670dbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fdb4218337410c2b84b67c8ec47f3eabe9a48642073be8899b8f28e0b17ceedf"
    sha256 cellar: :any,                 arm64_linux:       "5a9fe2bbab4a21bd6f4697f3dc2b848eaaa1669029649c0802ae6a1e1e8d577c"
    sha256 cellar: :any,                 x86_64_linux:      "49b395ddc858213e9e36e093e231fbd35734fefa7b032d31a6404dee838cc421"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
