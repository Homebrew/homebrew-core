class Stackql < Formula
  desc "SQL interface for arbitrary resources with full CRUD support"
  homepage "https://stackql.io/"
  url "https://github.com/stackql/stackql/archive/refs/tags/v1.2.1139.tar.gz"
  sha256 "3e2f53f210391d993f68e0138a9214e2587352ff05d57d311f7d8c37928fe5a3"
  license "MIT"
  head "https://github.com/stackql/stackql.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ae8b297c2b724c95329ad4d12a3ad9d7f8df116009867c775ebced233eb26675"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b18eaa0593545b93709895f4e8b61d393e3954a60ab8cb56eac62ebd92663753"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b18eaa0593545b93709895f4e8b61d393e3954a60ab8cb56eac62ebd92663753"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b18eaa0593545b93709895f4e8b61d393e3954a60ab8cb56eac62ebd92663753"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7061aff23e81c78b67eba2d2b01074628472ebb36471bcfc0ed87ac6410275ee"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e61bf97c62aa0e06ec2c255d8a4d43d5727a774c014c0e0c38688d1f0de4c5db"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildMajorVersion=#{version.major}
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildMinorVersion=#{version.minor}
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildPatchVersion=#{version.patch}
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildCommitSHA=#{tap.user}
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildShortCommitSHA=#{tap.user}
      -X github.com/stackql/stackql/internal/stackql/cmd.BuildDate=#{time.iso8601}
      -X stackql/internal/stackql/planbuilder.PlanCacheEnabled=true
    ]
    system "go", "build", *std_go_args(ldflags:), "./stackql"
  end

  test do
    assert_match "stackql v#{version}", shell_output("#{bin}/stackql --version")
    assert_includes shell_output("#{bin}/stackql exec 'show providers;'"), "name"
  end
end
