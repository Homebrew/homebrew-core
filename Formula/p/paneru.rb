class Paneru < Formula
  desc "Sliding, tiling window manager for MacOS"
  homepage "https://github.com/karinushka/paneru"
  url "https://github.com/karinushka/paneru/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "eb4a223ced44aaf5e6daef19337bc4c45c258847b04ef4ee356a18780b018c2f"
  license "MIT"
  head "https://github.com/karinushka/paneru.git", branch: "main"

  bottle do
    manifest_sha256 "e3c6ade27a5ecb42816d679fd3b7a369b389a2c912e42d564de834517c3c9bf6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "373db6a4412747457b3bb16d0e85b8e1c34ea7ff4889516c82ef7b7c3ec5fe65"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39b96d971e52657ec298acb2d6f6099146bb540e7609ebe46ab2f0a16d9d74df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "901242d86df29b028ba9f4a326c3b4b4651d58248e5ced9e8276f816bf073152"
  end

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  # The test verifies that the binary has been correctly installed.
  # Once the binary is installed, the user will have to:
  # - Configure the initial configuration file.
  # - Start the binary directly or install it as a service.
  # - Grant the required AXUI priviledge in System Preferences.
  test do
    assert_match version.to_s, shell_output("#{bin}/paneru --version")
  end
end
