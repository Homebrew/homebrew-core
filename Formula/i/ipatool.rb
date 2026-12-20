class Ipatool < Formula
  desc "CLI tool for searching and downloading app packages from the iOS App Store"
  homepage "https://github.com/majd/ipatool"
  url "https://github.com/majd/ipatool/archive/refs/tags/v2.8.2.tar.gz"
  sha256 "7c560dc530f3c3308d09383ea7227fbed426c99db8e3c6c6420d00b08042240b"
  license "MIT"
  head "https://github.com/majd/ipatool.git", branch: "main"

  bottle do
    manifest_sha256 "59f5596dd34256b1477aeec759105c01af114d1591332f0192f75892fbf321e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "831dfad7cc2c6c2d7fc8cd525feb23be5af7483514ba34a26744a4b1ebfe5c9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad205b77d268db2ccb9c362adbe784eb50eca0ab534e3f74bf2a33b881f1e8e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c838b2ae3b82ba4206d16f9db6df327e33cf6403b6f223c53cde07d2407fa80"
    sha256 cellar: :any,                 arm64_linux:       "c9f3479cf8df58ec4476206c18614277f04d8063d065474328a262d7570215df"
    sha256 cellar: :any,                 x86_64_linux:      "8f6452bf05e810de365a4e8e879e646f335f498cf4b4ea13f771cec7bf464852"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(ldflags: "-X github.com/majd/ipatool/v2/cmd.version=#{version}")

    generate_completions_from_executable(bin/"ipatool", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ipatool --version")

    output = shell_output("#{bin}/ipatool auth info 2>&1", 1)
    assert_match "failed to get account", output
  end
end
