class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.110.tar.gz"
  sha256 "51699a55bd11bc06cfc2d348c70a9fb7fb360428693e70a343002967f368a505"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "73701360ace1e29b7540e5354962d8815976d90d92d95013a799ffbed5b59f79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9e0c6d073594ccc7f7aafe9ee5915accb285a89729d9f7ca8f7d2587d043e26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3cf0bc354e7552ea45773f704d68e7d43d799b571af2d760e847554f96c09570"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b85b5498227a231cd14e1bec0832322adda0982b9915b2592f33ea3430b843a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ebdb6c91b740e30f2bd6e060d1614f871215b99453b0091e097a399c1021785"
    sha256 cellar: :any,                 x86_64_linux:      "aeceed9cdb732da403bc93dc61c25cbcc64534b8f44f46459e48d7119daa09c4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/goretk/redress/blob/develop/Makefile#L11-L14
    gore_version = File.read(buildpath/"go.mod").scan(%r{goretk/gore v(\S+)}).flatten.first

    ldflags = %W[
      -X main.redressVersion=#{version}
      -X main.goreVersion=#{gore_version}
      -X main.compilerVersion=#{Formula["go"].version}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"redress", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Version:  #{version}", shell_output("#{bin}/redress version")

    test_bin_path = bin/"redress"
    output = shell_output("#{bin}/redress info '#{test_bin_path}'")
    assert_match "Build ID", output
  end
end
