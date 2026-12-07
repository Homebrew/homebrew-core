class Gf < Formula
  desc "App development framework of Golang"
  homepage "https://goframe.org"
  url "https://github.com/gogf/gf/archive/refs/tags/v2.10.7.tar.gz"
  sha256 "8be2a944762b0ed682a6dff94d73d54e7d618a7770accd4dbfa573caf3a9eee6"
  license "MIT"
  head "https://github.com/gogf/gf.git", branch: "master"

  bottle do
    manifest_sha256 "f846da89bd0aac729622cd0f80cd76dcd40dee4d219ee6866ac04353666d5e92"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0103b50e0ae719b40ef17a1bede4957802ed01514d16f083f1411425c0b02b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a0103b50e0ae719b40ef17a1bede4957802ed01514d16f083f1411425c0b02b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0103b50e0ae719b40ef17a1bede4957802ed01514d16f083f1411425c0b02b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1837c074498aa2bad2790bc4a9d759dea705cff1e833947f02e26eb5ba860db5"
    sha256 cellar: :any,                 x86_64_linux:      "9c429a5504ffcdca3ea8a8533ed8b4a3d3337f2aa5eff9000e45588e68062fb6"
  end

  depends_on "go" => [:build, :test]

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "cmd/gf"
  end

  def install
    cd "cmd/gf" do
      system "go", "build", *std_go_args
    end
  end

  test do
    output = shell_output("#{bin}/gf --version 2>&1")
    assert_match "v#{version}\nWelcome to GoFrame!", output
    assert_match "GF Version(go.mod): cannot find go.mod", output

    output = shell_output("#{bin}/gf init test 2>&1")
    assert_match "you can now run \"cd test && gf run main.go\" to start your journey, enjoy!", output
  end
end
