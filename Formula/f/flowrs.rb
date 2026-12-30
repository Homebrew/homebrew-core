class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.21.0.tar.gz"
  sha256 "10977937be77f43c23d8614c89a65958d29d513217b8ff4bf347b5a00f42b340"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1bfe95c53be193df5e9da9771053f426be5d0f7e575bb2b4b563cee5f2e2af98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a8d935f874272d152bc0d8c5692356f6aa6532522832c85680aa4d42ad8fc64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f004f2a2b961f802a96d78493f2cb4dc3364305e7815bbb10dd6d270d9e03fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0da7af6a2420bfc4f4aab8860cc8650ec7b3f5a6388a80381910abe24daa2b24"
    sha256 cellar: :any,                 arm64_linux:       "b874f017438c3cbc7c583cd1daaafe74e10172612f269c629c437efa23c9e3c4"
    sha256 cellar: :any,                 x86_64_linux:      "60b78ccd3132747cc2d231391b1bf338b1642a6742cc026c197942db6b978b50"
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
