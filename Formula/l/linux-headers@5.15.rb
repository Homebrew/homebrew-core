class LinuxHeadersAT515 < Formula
  desc "Header files of the Linux kernel"
  homepage "https://kernel.org/"
  url "https://cdn.kernel.org/pub/linux/kernel/v5.x/linux-5.15.227.tar.gz"
  sha256 "57f3c4f643d5205da0dcc831807f91dc3fbe77366edf90bb397f54537b01e00f"
  license "GPL-2.0-only" => { with: "Linux-syscall-note" }
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?linux[._-]v?(5\.15(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "784a3ab0c178e9d5887f3c36d269b6f7406e43e32cee315f581a7d309a629ef5"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "dbc4cdba62b85604942481875815155c4c8c07e0d760028ec44ed82ef6a38f59"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "1072391c5797bcc2ce62fb8151e58370135286cebfab097c841382f017c54dda"
  end

  keg_only :versioned_formula

  # Projected EOL of Dec 2026 and not used by any Homebrew glibc
  deprecate! date: "2026-12-31", because: :unmaintained
  disable! date: "2027-12-31", because: :unmaintained

  depends_on :linux

  deny_network_access!

  def install
    system "make", "headers"

    cd "usr/include" do
      Pathname.glob("**/*.h").each do |header|
        (include/header.dirname).install header
      end
    end
  end

  test do
    assert_match "KERNEL_VERSION", (include/"linux/version.h").read
  end
end
