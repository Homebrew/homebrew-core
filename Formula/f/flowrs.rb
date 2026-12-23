class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.4.tar.gz"
  sha256 "5a3d73892697e45c88d44bb6ae5e367caefef4f97d05994ee517a231b4bf4229"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b985d5f08d9098d04477c6300d78cd2a26e35f209852ac34b028e1534f144ffc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2fde1c80d2a4f9cb56febf6c52a98809f60d697c937a7cca43c69347cf0c37c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c63c45fbacf0195fc8c8902b865bac6d8cf8c73dbb4b64771576c3757b7323f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bc611be2cb070dfcb594999bdc2816c9b8b1bd815ca8f1eab8a9de380d8f79f"
    sha256 cellar: :any,                 arm64_linux:       "2aa15efa2dd9ed6fdea15bf01459835539c89625437692239f148ac56b2e9224"
    sha256 cellar: :any,                 x86_64_linux:      "9af6e2fea49123393b5220e233f09afb810f620493308b2ce8d3966515bbbe89"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
