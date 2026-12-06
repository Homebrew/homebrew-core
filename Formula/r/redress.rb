class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.104.tar.gz"
  sha256 "61ee57a7f9d0bec6a802dd71e50561cb5c1056851658fb0188ef346378fa3a58"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "77e2257c53a72d765cf6822aeb01f319898dd20cec5e2a2f787d045499961bb8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e33bb946e99c911562418c69500f7b77dddee6f13ee25db2ed4506e81914b0b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d980660f7634fbc0b4d6a9cdf681f1fe39a2121ad0a1a9ce0d27cf1920f80ce5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53e80fd5e4aa695645241381d78af69e8142a9847649c36b08ddd375fd2f04d3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "16a8f34be206aa5193b8f1296e9037fc0ce0c34f16265de583af7030e82a4cd2"
    sha256 cellar: :any,                 x86_64_linux:      "9cd971f69b2519a1169ebf4820c5a74e5a4caa1c2d250a8229168c4b6031b135"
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
