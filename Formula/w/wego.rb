class Wego < Formula
  desc "Weather app for the terminal"
  homepage "https://github.com/schachmat/wego"
  url "https://github.com/schachmat/wego/archive/refs/tags/3.0.1.tar.gz"
  sha256 "5ee182f9a821f148a9e810c442bfe6f082276dc65e48782eb1d8e74c0f6ab234"
  license "ISC"
  head "https://github.com/schachmat/wego.git", branch: "master"

  bottle do
    manifest_sha256 "32b4fa07fe854a666a62f148dfdcdfc39573a94da0119e1276af366fcb602dd2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ab3d4dedf57756b5102241f79033753f72bce8f86685d92ca1b9ee86ec1ebfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ab3d4dedf57756b5102241f79033753f72bce8f86685d92ca1b9ee86ec1ebfd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ab3d4dedf57756b5102241f79033753f72bce8f86685d92ca1b9ee86ec1ebfd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "76714eec9070532318eab54a53f59d03448bafa6dc37668add4f57bedb9dfb9f"
    sha256 cellar: :any,                 x86_64_linux:      "74280b7dfea344b094cc83e275d24bcc3df510ae26a85e3488e1267be4c98a4d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    ENV["WEGORC"] = testpath/".wegorc"
    assert_match(/no .*API key specified./, shell_output("#{bin}/wego 2>&1", 1))
  end
end
