class Versitygw < Formula
  desc "Versity S3 Gateway"
  homepage "https://www.versity.com/products/versitygw/"
  url "https://github.com/versity/versitygw/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "e6d0d149767e2b11862ebaec16f785f480ba2e423a60f16f2134fd941d7d6cf4"
  license "Apache-2.0"
  head "https://github.com/versity/versitygw.git", branch: "main"

  bottle do
    manifest_sha256 "1dbb14c2c8af2d77b3bf24d43b6f30be34027ed1bddbda92fdee07d861e99a08"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28b94614d0b933937877ee3f11edd31a659c0f5fccf478ac373d7ab669703493"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be1169e0ef50e51f14e967be7e5751a4d2a221c0bd0096c2b1f87c4eabf855b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4724eaf89de01459818550c844f5723bafa79fb08dd8ccbaea321fcad9ff40a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f0383a77902742869233d4d95077419c7688d2689dc686405ce4a97b288155a"
    sha256 cellar: :any,                 x86_64_linux:      "b9c1d33743f91a9ec309d34dfe45dadd2a9462b1ce57961912a063b11e2bf3e7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.BuildTime=#{time.iso8601} -X main.Build=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/versitygw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/versitygw --version")

    system bin/"versitygw", "utils", "gen-event-filter-config"
    assert_equal true, JSON.parse((testpath/"event_config.json").read)["s3:ObjectAcl:Put"]

    output = shell_output("#{bin}/versitygw admin list-buckets 2>&1", 1)
    assert_match "Required flag \"endpoint-url\"", output
  end
end
