class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.42.0.tar.gz"
  sha256 "1d96ddb2ff910ec88ac7db4a0ec032dce963d168660da5434b4af4515e3feaf4"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ecd74f98548bee5cf1eb3350e62823a0185be10abc6d6802aff154ed4a3f6bd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d074876ca6fff80e5efa6ac7320a764b337d6252ea5c1ce10d1faa941d442a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d074876ca6fff80e5efa6ac7320a764b337d6252ea5c1ce10d1faa941d442a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d074876ca6fff80e5efa6ac7320a764b337d6252ea5c1ce10d1faa941d442a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e40aac45257913f743ad40503b78bb68a8f35a3447d6dabdad23f37d2e9214fd"
    sha256 cellar: :any,                 x86_64_linux:      "e0ea623b66a7a8d3f8db1c9bbaeb8c7db9102dcf1860e2b7caf95ae3a87eaa0b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
