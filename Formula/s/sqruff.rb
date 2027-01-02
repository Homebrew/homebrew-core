class Sqruff < Formula
  desc "Fast SQL formatter/linter"
  homepage "https://github.com/quarylabs/sqruff"
  url "https://github.com/quarylabs/sqruff/archive/refs/tags/v0.46.0.tar.gz"
  sha256 "8a9d2f025c43eed3fa8d0c2181e3c796c76d88968caf9eb42d09acdff3b41e6c"
  license "Apache-2.0"
  head "https://github.com/quarylabs/sqruff.git", branch: "main"

  bottle do
    manifest_sha256 "88268d3b8de42acb5db251d1ce13091ddd9b02377501d61a43bb83d285c5fc97"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "501a8fe8a0c2af1f5a2eff737b3d903d3c43019e3dc8164ff36e4885018d313a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a29ca92e2abd32a9f25f513fa3acf9af561a4d879d7e4e22d8a62ae9eee5d3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96e1f82e03bbffb540eee376ba5a50dcc884bbc45ab6f91cde053ef296037c38"
    sha256 cellar: :any,                 arm64_linux:       "acc73cf9a1377ed8d8d9c0d8a5e9ed4dbc652e33ec7d439377eb93ceb4adf668"
    sha256 cellar: :any,                 x86_64_linux:      "472036b8d0e1e4c74a07332673346fc2361a05b33e15a319bdcc073c536c4810"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin", "sqruff", *std_cargo_args(path: "crates/cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sqruff --version")

    assert_match "AL01: [aliasing.table]", shell_output("#{bin}/sqruff rules")

    (testpath/"test.sql").write <<~SQL
      SELECT * FROM user JOIN order ON user.id = order.user_id;
    SQL

    output = shell_output("#{bin}/sqruff lint --format human #{testpath}/test.sql 2>&1")
    assert_match "All Finished", output
  end
end
