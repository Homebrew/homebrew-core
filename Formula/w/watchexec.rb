class Watchexec < Formula
  desc "Execute commands when watched files change"
  homepage "https://watchexec.github.io/"
  url "https://github.com/watchexec/watchexec/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "ec634f5d8958e6fbe7010c8ff132a61373840f516bdcf742176cd81577218c51"
  license "Apache-2.0"
  head "https://github.com/watchexec/watchexec.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:cli[._-])?v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "70e9488daf08efd9ab0a724d326d412283f34a2f22580e25d4de03a11411fe75"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6bd2bb832d184a53e24744fdf273ed18c5ba286fb4d57b6c052f45519f9aca0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f214835ded1547eb3c5662729fd4bcb99050f8439321c65101caec2d756f9cea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47da73fa7c511d4f706291230184ceedd7763781b76958e28eb03c8715e78ad7"
    sha256 cellar: :any,                 arm64_linux:       "02ebb7e5694c8fa61429e3ef3f1141ac859f569e3dd441a1446dc5a92d736004"
    sha256 cellar: :any,                 x86_64_linux:      "749a80e0a71132c22ac086329ef78f5dd8e1edca29fc5fbf37c8aab4107c8d56"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    generate_completions_from_executable(bin/"watchexec", shell_parameter_format: "--completions=")
    man1.install "doc/watchexec.1"
  end

  test do
    o = IO.popen("#{bin}/watchexec -1 --postpone -- echo 'saw file change'")
    sleep 15
    touch "test"
    sleep 15
    Process.kill("TERM", o.pid)
    assert_match "saw file change", o.read

    assert_match version.to_s, shell_output("#{bin}/watchexec --version")
  end
end
