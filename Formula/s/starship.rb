class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.1.tar.gz"
  sha256 "5594f98715739cd399f5ffccedafe1ae3b159985d8bcd6cbc73ccf7e1b2c2c34"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    manifest_sha256 "40aee4ce6522c53c6fe0cabeb2da48ed4d6de6336cf170c52b77558261089ebd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6c42a1ae43b3904146099507a20e718b738b7737daaff49f82d86e736c3c11a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3370fc5f43fcc996d65f17c488b2d77000ca6445a0e61013ee160f325f11d06f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b607cb377f9acc4864aaf364cd5e17419510553a86737f556a1fd52e67536048"
    sha256 cellar: :any,                 arm64_linux:       "fe40748ffb33e77d2015fa18020ca9e38570aa3fc6c346b7c4a1415458a7a45f"
    sha256 cellar: :any,                 x86_64_linux:      "b80db4cb4723845ce7fb98abce43c33121fc1827ae52c26c84ee553e3d3924f9"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"starship", "completions")
  end

  test do
    ENV["STARSHIP_CONFIG"] = ""
    assert_equal "[1;32m❯[0m ", shell_output("#{bin}/starship module character")
  end
end
