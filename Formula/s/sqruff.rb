class Sqruff < Formula
  desc "Fast SQL formatter/linter"
  homepage "https://github.com/quarylabs/sqruff"
  url "https://github.com/quarylabs/sqruff/archive/refs/tags/v0.45.0.tar.gz"
  sha256 "d29ca7297214b937a8b0722b5236aef19d46a296876c61bbfd91daad32641e34"
  license "Apache-2.0"
  head "https://github.com/quarylabs/sqruff.git", branch: "main"

  bottle do
    manifest_sha256 "88351b35ba193ba4dd85603e5296ecde6fe72bc63beeaa411010cddc6ae8e927"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b778ce29e4b1291df552b8ffb5968ee9eee530d3aacb75c45d3427c2eb48aa6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9cfcfdd4b28aa18fcd159bd60eed81aaea4e70a12eb92d910bee16b965a97b88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ecbdbaa474e2276788bd8d90c9b668a4e4e32e9e25456c7ac75c475bf73e27b"
    sha256 cellar: :any,                 arm64_linux:       "9853495d653562ef200b71ae02af5fc01f24aa0dc99f601e92934e142b612b53"
    sha256 cellar: :any,                 x86_64_linux:      "5b7906678e3a867fed237d5816f8a2f1400526d91a70b947816dd10309eb1928"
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
