class Watchexec < Formula
  desc "Execute commands when watched files change"
  homepage "https://watchexec.github.io/"
  url "https://github.com/watchexec/watchexec/archive/refs/tags/v2.9.0.tar.gz"
  sha256 "d4bdcd0445991a41ba1bdfacc336085d8357d06a20832adda391a106fd00447d"
  license "Apache-2.0"
  head "https://github.com/watchexec/watchexec.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:cli[._-])?v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c0e95969f663586200b76d0b66d68605335beb07af8d0e701e89c1db49ff2076"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5037b482839f766617c923e3131dfba1d41dc67945fc0e57fb015a956776f171"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba4f00bac7af120892d7807cd692f78fd7e57cb26fc0515d23c7cd087b65d9a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b0164aab522ccdb4f1a0ba02ff29b7c2f019ce7a717800988ac17006831832c3"
    sha256 cellar: :any,                 arm64_linux:       "2454282688d22f13eb3cf9d984b242fac7d57699d7dcfe1e33bcc33ca49d3243"
    sha256 cellar: :any,                 x86_64_linux:      "483992cbf2287796dd1eb6cf2c0455881224fd03f204b361afc0ef5941d1b7d3"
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
