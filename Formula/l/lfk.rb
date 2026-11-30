class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.22.tar.gz"
  sha256 "e9a619fb95899ada12a9f2e0307dbb05777fd89035ac1a5b59d4a8c74fca61c6"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2dd4ebca9fa49a37dcfc5c924512bf0018f4e5424da96b119285652c312bfcec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ed46db972e62501518080ca52398e45578ff763b7cee12bf51ff2ba6d46aacb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ed46db972e62501518080ca52398e45578ff763b7cee12bf51ff2ba6d46aacb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ed46db972e62501518080ca52398e45578ff763b7cee12bf51ff2ba6d46aacb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "998b037c791ebc3bc5014bfb12b9e1691e5d53c1d69d18bbb918731c62bd0a2e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6fab56bc79a0ea6ecbc5d4f6b4d59a4b31a4ff334639569f5bc24eb0471917be"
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
