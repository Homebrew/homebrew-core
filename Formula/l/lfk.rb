class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.24.tar.gz"
  sha256 "430657dc9e9f1c6cf6ad787af97d00091f95b2146065719661910d18de1e59d6"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "dd01e04b3a67fbfee41fd1a04e7995bf5a66c6b5557f4ac8c43f24c2f1210b03"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ece5dfcc50b039b66458b9e09a9ea33bf6c2707ead3ac03531b81f03c84411ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ece5dfcc50b039b66458b9e09a9ea33bf6c2707ead3ac03531b81f03c84411ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ece5dfcc50b039b66458b9e09a9ea33bf6c2707ead3ac03531b81f03c84411ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e9cc6ba6436aa3e7d9b7c19377006cf3777799fbef52ecaae66ac37eec76cd0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6a710d358dae797ecf9c1f18494ada490b44ccfa30af93a6a1447138fb1c082a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/janosmiko/lfk/internal/version.Version=#{version}
      -X github.com/janosmiko/lfk/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"lfk", shell_parameter_format: :cobra)
  end

  test do
    # This program is TUI-only
    assert_match version.to_s, shell_output("#{bin}/lfk version")
  end
end
