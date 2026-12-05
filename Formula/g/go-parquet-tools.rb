class GoParquetTools < Formula
  desc "Utility to deal with Parquet data"
  homepage "https://github.com/hangxie/parquet-tools"
  url "https://github.com/hangxie/parquet-tools/archive/refs/tags/v1.58.4.tar.gz"
  sha256 "e415986ec5c80084a3170b26ae2f5ce4b713803fb71b3fe113d30fa3007d1357"
  license "BSD-3-Clause"
  head "https://github.com/hangxie/parquet-tools.git", branch: "main"

  bottle do
    manifest_sha256 "4a32a71637e5d9db3db0022241ffd94f956cfb9f196e1bb1b4dbad6abc3c7697"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0627a2e61541b059bd596866f1d23b2d09749009d9387b9d9f5ea6379f9af18d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0627a2e61541b059bd596866f1d23b2d09749009d9387b9d9f5ea6379f9af18d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0627a2e61541b059bd596866f1d23b2d09749009d9387b9d9f5ea6379f9af18d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d9ecba6ffda1149aa0e9c3dc25fc6f867143884f072ee2a7dd4ef10603a38b88"
    sha256 cellar: :any,                 x86_64_linux:      "e91dbcda97c6bbe48bd87572fcbcfcaa006c532efc3236e7ea96ead834901e8c"
  end

  depends_on "go" => :build

  # `test do` block downloads a test fixture resource
  resource "test-parquet", :test do
    url "https://github.com/hangxie/parquet-tools/raw/950d21759ff3bd398d2432d10243e1bace3502c5/testdata/good.parquet"
    sha256 "daf5090fbc5523cf06df8896cf298dd5e53c058457e34766407cb6bff7522ba5"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/hangxie/parquet-tools/cmd/version.version=v#{version}
      -X github.com/hangxie/parquet-tools/cmd/version.build=#{time.iso8601}
      -X github.com/hangxie/parquet-tools/cmd/version.source=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"parquet-tools")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parquet-tools version")

    resource("test-parquet").stage testpath

    output = shell_output("#{bin}/parquet-tools schema #{testpath}/good.parquet")
    assert_match "name=parquet_go_root", output
  end
end
