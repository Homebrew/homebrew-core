class Gomi < Formula
  desc "Functions like rm but with the ability to restore files"
  homepage "https://gomi.dev"
  url "https://github.com/babarot/gomi/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "64eb6d0c52652a015e0de24255c5b83d11cf505e8deb3b12d90773812603e854"
  license "MIT"
  head "https://github.com/babarot/gomi.git", branch: "main"

  bottle do
    manifest_sha256 "0ed9b8e43dde98fc3b53267e730c4abac701e2edf314f5d1c74cb9a3a83bcef7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d62f6df9e76488d27107f183171aea445792eed13dbc72d8c4658de9c551dcd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d62f6df9e76488d27107f183171aea445792eed13dbc72d8c4658de9c551dcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d62f6df9e76488d27107f183171aea445792eed13dbc72d8c4658de9c551dcd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3792b78ec71ff3803040c6b0f8c36c99ef93c7c25287ec3340d95ad13ed5abb5"
    sha256 cellar: :any,                 x86_64_linux:      "1f5f9107cfe95685419039feb1b13eb5e468affe1edf4bf03d724f42f446ee9c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.revision=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["TMPDIR"] = testpath

    # Create a trash directory
    mkdir ".gomi"

    assert_match version.to_s, shell_output("#{bin}/gomi --version")

    (testpath/"trash").write <<~TEXT
      Homebrew
    TEXT

    # Restoring is done in an interactive prompt, so we only test deletion.
    assert_path_exists testpath/"trash"
    system bin/"gomi", "trash"
    refute_path_exists testpath/"trash"
  end
end
