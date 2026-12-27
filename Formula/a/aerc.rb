class Aerc < Formula
  desc "Email client that runs in your terminal"
  homepage "https://aerc-mail.org/"
  url "https://git.sr.ht/~rjarry/aerc/archive/0.22.1.tar.gz"
  sha256 "d6123b6c54ab07140abb10b9f2a607c1c5d63ac1254879d03a9d401847ea4cb9"
  license "MIT"
  head "https://git.sr.ht/~rjarry/aerc", branch: "master"

  bottle do
    manifest_sha256 "8b6011768e252b34bfb4d61bd70b4c30ee949b646c008cc9191563e716a919bc"
    sha256 arm64_golden_gate: "2cf415d0082b553a66f6d8ce374f0187255a2685fb7aaa20d0304b99f2bc79fd"
    sha256 arm64_tahoe:       "99cf4432f2931d44ae031f100a8e54ffd6b6d0b16f7a8afe464ef69438e61f6a"
    sha256 arm64_sequoia:     "5ecd557bf90d19e839979b2a6ebcc6146d6a5f7aed92b375b17f059d9bb9ea82"
    sha256 arm64_linux:       "5b30d63dc144baaf01ef0caf60624c3593e34cdcaef5079810f447420ba54765"
    sha256 x86_64_linux:      "d0dc482513c9b2bdba8f5f62167f0f53477f140fe2a7b44e15f8613f8159a791"
  end

  depends_on "go" => :build
  depends_on "scdoc" => :build
  depends_on "notmuch"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV["BUILD_OPTS"] = "-buildmode=pie -trimpath"
    end

    system "make", "PREFIX=#{prefix}", "VERSION=#{version}"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    output = shell_output("#{bin}/aerc -v")
    assert_match(/aerc #{version} \+notmuch\.*/, output)
  end
end
