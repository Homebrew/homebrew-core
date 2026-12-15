class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.108.tar.gz"
  sha256 "132dc2b292c45e090c6182e0fba4ca086c74315733a694107b455122cecc590b"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4697a0a2673eb70ef888b1cb14cbe5e5ff11310f9cb94b9bd83045ab515bb48d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "411ee330d6b672ad4d2802595dba80cd1d0abff5ca75ec12d54a1f79ca3a18cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a403eb2c552cd27613723bb1590b18e3bae9242f8eae48c5da681ba63870163"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39bc28c33e0d18b54ab3970f9de46f4ecc2cbae78ac0eaac037fe8d7a4ecc757"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5c6e206d9fd4accb6e710faac82f2d22a1d9b4bdca0a108a42b698c5436aa870"
    sha256 cellar: :any,                 x86_64_linux:      "24b8a4b552ed912d84ec06255653945da709a71ddeb01d75e5d6f5cdfd34f5a0"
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
