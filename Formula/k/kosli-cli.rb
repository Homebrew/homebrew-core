class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.62.1.tar.gz"
  sha256 "ddbe48876c819c2d716ebb1831947147fa0db4fe759b4c4df70facfe54254fee"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dcc03e373504bb5ec03c8b5cfd4f6e927d039067bf0282f944b0fbc13e1c41fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba10340beadd94d5b252f1d553de9bfa5b982517a7307f9f305cf1466526ac75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80fdb9a56f138aaf4b96d513a43ba59d158ca7bc4074609e88bbbf0907577ca1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2bf8f6d8031c90401b34008077088a8dd9dfe5c4a8841bb86c20148063d490f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "75a80b899cecd5eaffc262856502ead0b80addeda52a51bc0973b2acdee23b7a"
    sha256 cellar: :any,                 x86_64_linux:      "9ea94277089eb9543bb8c903c4bca236d438ca4d402f0f8ea6a7ef9be97a889a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
