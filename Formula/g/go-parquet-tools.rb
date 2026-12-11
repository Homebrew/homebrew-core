class GoParquetTools < Formula
  desc "Utility to deal with Parquet data"
  homepage "https://github.com/hangxie/parquet-tools"
  url "https://github.com/hangxie/parquet-tools/archive/refs/tags/v1.58.5.tar.gz"
  sha256 "6ca5af5c12a2f5d7b6074a3627ca553c43479f4bdb893e9745616632f5cb5f3c"
  license "BSD-3-Clause"
  head "https://github.com/hangxie/parquet-tools.git", branch: "main"

  bottle do
    manifest_sha256 "32134d8e7ce48566155770cf6cda16091c48552a06c3072a90c5e818195d714c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "106947e0d4c9e09ac8da332a24611d30a63f96adb6d7bbb14f08fece3b1e095c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "106947e0d4c9e09ac8da332a24611d30a63f96adb6d7bbb14f08fece3b1e095c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "106947e0d4c9e09ac8da332a24611d30a63f96adb6d7bbb14f08fece3b1e095c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "559719be362275c136196d6316a8fafbb29abea2499c2e65d6ab8c6e19f7f2cc"
    sha256 cellar: :any,                 x86_64_linux:      "63fa62809514bab6e804fbf91e2aad0513b05461cd8c6f9793753b6fc66633b4"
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
