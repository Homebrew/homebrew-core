class ClickhouseSqlParser < Formula
  desc "Writing clickhouse sql parser in pure Go"
  homepage "https://github.com/AfterShip/clickhouse-sql-parser"
  url "https://github.com/AfterShip/clickhouse-sql-parser/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "649b7bb0dc5e62aa00030f040fc4931a9cf6698f3170acc7c0a624440dd20fdf"
  license "MIT"
  head "https://github.com/AfterShip/clickhouse-sql-parser.git", branch: "master"

  bottle do
    manifest_sha256 "3bf49447d52ae0f11090c42d48a6f16da6a29810617578dcf812f3665b292de0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0b0d92eecbadec6a2dc3dc034d00ca402a1c782d5d1ec02d38c67266de7020b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0b0d92eecbadec6a2dc3dc034d00ca402a1c782d5d1ec02d38c67266de7020b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0b0d92eecbadec6a2dc3dc034d00ca402a1c782d5d1ec02d38c67266de7020b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0decf86a7f6ed1ad7083dc28674e9207cf273eb8e56d28f26a18518ad69d65db"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d749fb511608de85f2aab7edb7ab6734fde58275a32677bfb0deb6a83106c420"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    output = shell_output("#{bin}/clickhouse-sql-parser -format \"SELECT 1\"")
    assert_match "SELECT 1", output
  end
end
