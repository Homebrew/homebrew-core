class Stackql < Formula
  desc "SQL interface for arbitrary resources with full CRUD support"
  homepage "https://stackql.io/"
  url "https://github.com/stackql/stackql/archive/refs/tags/v1.2.1028.tar.gz"
  sha256 "8d5ab0c1af1dfc36cc8341d9d7c69381979a94ed04834601954efad454537ea8"
  license "MIT"
  head "https://github.com/stackql/stackql.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "526634f41395463032e20716d0716f8e8ab27d43efa9d401a4e6fc66763ca429"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d85bd56c61f8d267e696407a82dbf742a47bf76c4a8f290d2d5ce8df6b9b5148"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d85bd56c61f8d267e696407a82dbf742a47bf76c4a8f290d2d5ce8df6b9b5148"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d85bd56c61f8d267e696407a82dbf742a47bf76c4a8f290d2d5ce8df6b9b5148"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8a00ebc43c695d9e0e91b28c42f2eaf66b8c61a30dda79da3c7e80eb4a5cba32"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "010a393e9ca269b37faec0887b14b5fcd6532c16e0c5b62707b2db011361395c"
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
