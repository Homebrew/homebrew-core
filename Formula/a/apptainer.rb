class Apptainer < Formula
  desc "Application container and unprivileged sandbox platform for Linux"
  homepage "https://apptainer.org/"
  url "https://github.com/apptainer/apptainer/releases/download/v1.6.1/apptainer-1.6.1.tar.gz"
  sha256 "93f6ac63d59ab68ec618b857c38be8faf7e12d857c1129c40e01661fa39ba8b9"
  license "BSD-3-Clause"
  head "https://github.com/apptainer/apptainer.git", branch: "main"

  bottle do
    manifest_sha256 "32d4e61710f7976473aed8aa73e4477fab29d5798172e094c400cb0fbd906b44"
    sha256 cellar: :any, arm64_linux:  "805e897451b1e4bf2359fbcba174880e6f30d25c5ae9be49da3da5f9ee1af0cc"
    sha256 cellar: :any, x86_64_linux: "e81199e2c7f4f6ede72d45e2b98d2ec2d7d2944ef741a1f68e8c7d85bf7fbf5e"
  end

  # No relocation, the localstatedir to find configs etc is compiled into the program
  pour_bottle? only_if: :default_prefix

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "libseccomp"
  depends_on :linux
  depends_on "squashfs"

  deny_network_access!

  def fetch
    system "go", "mod", "vendor"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if Hardware::CPU.arm?

    args = %W[
      --prefix=#{prefix}
      --sysconfdir=#{etc}
      --localstatedir=#{var}
      --without-suid
      -P release
      -v
    ]
    ENV.O0
    system "./mconfig", *args
    cd "./builddir" do
      system "make"
      system "make", "install"
    end

    generate_completions_from_executable(bin/"apptainer", shell_parameter_format: :cobra)
  end

  test do
    assert_match(/There are [0-9]+ container file/, shell_output("#{bin}/apptainer cache list"))
    # This does not work inside older github runners, but for a simple quick check, run:
    # singularity exec library://alpine cat /etc/alpine-release
  end
end
