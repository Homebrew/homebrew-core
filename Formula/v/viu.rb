class Viu < Formula
  desc "Simple terminal image viewer written in Rust"
  homepage "https://github.com/atanunq/viu"
  url "https://github.com/atanunq/viu/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "a03981b0a6ff8cff88e45d59086380e7cbfd88c5c323d14788a9ae159f1fe552"
  license "MIT"
  head "https://github.com/atanunq/viu.git", branch: "master"

  bottle do
    manifest_sha256 "3cfa45e30ddbff69bccfe380bef3a6772c2a2c488f87602cdc9080637bb9ce9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a15598b55fcf36078c0598114b9439d7e121ef4a8c303fa2bcde1f118e6a22ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "09885878f433e163a0dbfe6aa6787cb18cfbe11437cd17495f33156bdb85b4d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dbab955b26cf1a17c3189009a37a9ec60eb45de5cc55a27b52c48a0635b3d7b8"
    sha256 cellar: :any,                 arm64_linux:       "71d2aef67142bab8d054ac90f8ac330742f4cab0777d80824cbe5dbf54663495"
    sha256 cellar: :any,                 x86_64_linux:      "87a117987382c8d1d6d6caf51a6f0c255735101df1ac360a675a8dee60d026b1"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    expected_output = "\e[0m\e[38;5;202m▀\e[0m"
    output = shell_output("#{bin}/viu --blocks #{test_fixtures("test.jpg")}").chomp
    assert_equal expected_output, output
  end
end
