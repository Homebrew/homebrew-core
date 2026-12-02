class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.23.tar.gz"
  sha256 "d11e108e5cdd4e9d366bbf2ab49a0d656fd43b546c5af5ad5ef6fdddb510f9f4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0470dd322ff53cf4f085042cefbb05968017a80cf390f305248a6e2d0bb60309"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "762c488bd86176b6bd95284d087d0abff2e3cf745c0a08be6948506f80ed46ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "762c488bd86176b6bd95284d087d0abff2e3cf745c0a08be6948506f80ed46ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "762c488bd86176b6bd95284d087d0abff2e3cf745c0a08be6948506f80ed46ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "496571305f8f04d7c47830b92b4dc988c5dc884d13254d957030c72d2ed1334c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "192ab6380b3c700549d29e2003ac6c26f9b78242fe298eb5e43e0ff33b302b4a"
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
