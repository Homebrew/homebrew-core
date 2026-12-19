class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.6.tar.gz"
  sha256 "be6174d6c6f06a1b709b988289bcbee9ee1b3ac614ed3cb77935877ed1296e84"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8e4c65fba126b0de88a2af1629b694053d74459a8b93f3bef9ee38fed0e7d4d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0586994fa77705d7f18dad905695df0397223271ab230b742ddf5b9040af8c3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed253e67ba640f34fc2b6a65f13d66c5119102fea798d710a041590ada7f8dbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14fc81f6cf115009e6dd9cac08a37272d3cffff6e75026ae94bef87432b805b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9fe6a0b3416a88e6d9839fe47d105e2ee91edd4be0639345be225d389e1ebf67"
    sha256 cellar: :any,                 x86_64_linux:      "74cf8feb02fe5e6c942bc9bae11fcd60e540db8dafe0259dff6e8aa3801ae67d"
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
