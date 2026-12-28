class GoParquetTools < Formula
  desc "Utility to deal with Parquet data"
  homepage "https://github.com/hangxie/parquet-tools"
  url "https://github.com/hangxie/parquet-tools/archive/refs/tags/v1.58.6.tar.gz"
  sha256 "0ce27f022e9d49957fb2cd04f91e68fc97f2a50272767637163bc539ed7ab0a1"
  license "BSD-3-Clause"
  head "https://github.com/hangxie/parquet-tools.git", branch: "main"

  bottle do
    manifest_sha256 "f8497790fb4a3de0167f24e3ec4a127590d504a7ddc37d4bcee17c35a0c05838"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eb672092d28b2c6010456950b091e8e470f748e23142c307cb7b2fd5281b259a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eb672092d28b2c6010456950b091e8e470f748e23142c307cb7b2fd5281b259a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb672092d28b2c6010456950b091e8e470f748e23142c307cb7b2fd5281b259a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "774b336ebd00b0e4dbf56a3fab2cb7159f96bd1066b6804129ae6399e044e5c6"
    sha256 cellar: :any,                 x86_64_linux:      "82130460038eb0cc3343c5ba8d1908986d7107cad814ed0dca4742da94e580ce"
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
