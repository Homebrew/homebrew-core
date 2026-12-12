class Ttyplot < Formula
  desc "Realtime plotting utility for terminal with data input from stdin"
  homepage "https://github.com/tenox7/ttyplot"
  url "https://github.com/tenox7/ttyplot/archive/refs/tags/1.9.1.tar.gz"
  sha256 "314f3473a7a41b6eb4210079d453221fdcd04a502509f404cb02888802b9252f"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c1bd23e2b9844ad3ed724f164bc5dc832b2da08584eedf14b93037fc0b247b3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "65f6e6da032250a83454f589c0208c46fe545f694268263a5df15ef691ccf234"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "229a316bf9484877c1885cf38e07254adc7444e3c2cf5c98b146a8dba8c8630f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6296129b54975bf32c749b69cbd52ac988d87771e9d3bc5ac9972ddf398a4f2"
    sha256 cellar: :any,                 arm64_linux:       "e59c92297d37bbd48c1b5d1f55d58469b7aa5066513eadf704abb7ade8b4b1cc"
    sha256 cellar: :any,                 x86_64_linux:      "bb677b31f244f701521a643f0f3f2603abedb7e5dee46f154ae4be22099bf162"
  end

  depends_on "pkgconf" => :build
  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "make"
    bin.install "ttyplot"
  end

  test do
    # `ttyplot` writes directly to the TTY, and doesn't stop even when stdin is closed.
    assert_match "unit displayed beside vertical bar", shell_output("#{bin}/ttyplot -h")
  end
end
