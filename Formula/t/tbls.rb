class Tbls < Formula
  desc "CI-Friendly tool to document a database"
  homepage "https://github.com/k1LoW/tbls"
  url "https://github.com/k1LoW/tbls/archive/refs/tags/v1.98.0.tar.gz"
  sha256 "c905901730a5f4b6b76e10bf71e1c3260018cfb47b7aa470eea319fd23db38ef"
  license "MIT"
  head "https://github.com/k1LoW/tbls.git", branch: "main"

  bottle do
    manifest_sha256 "63a32f15b28d10b10e201154cf3a0903bc5ddd7fbe486c22b95fd0ab8452eaf5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31c930bd8f84f9d4761bbc84ae6e83ffffa263345bc4494772e4b51d512e90fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "daf99dcc8b3e253077f4bfdd5c4e9ec4c59498d8d3802fdbb9ec0f4ab6eb2252"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c58c67837efb49118963117ea239fbda8a14e38c5f63e32ca1ecc9b281fbcc74"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "24e923f36ac406aab93d7e52f3867d9a144d12ca63b6509f27028a16765e550e"
    sha256 cellar: :any,                 x86_64_linux:      "dfd80d078db5ae00e0199ef3ce185459cb4781b6e39b0b5300b90d028279a3b5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/k1LoW/tbls.version=#{version}
      -X github.com/k1LoW/tbls.date=#{time.iso8601}
      -X github.com/k1LoW/tbls/version.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"tbls", shell_parameter_format: :cobra)
  end

  test do
    assert_match "unsupported driver", shell_output("#{bin}/tbls doc", 1)
    assert_match version.to_s, shell_output("#{bin}/tbls version")
  end
end
