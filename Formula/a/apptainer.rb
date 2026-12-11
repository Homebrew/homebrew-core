class Apptainer < Formula
  desc "Application container and unprivileged sandbox platform for Linux"
  homepage "https://apptainer.org/"
  url "https://github.com/apptainer/apptainer/releases/download/v1.6.0/apptainer-1.6.0.tar.gz"
  sha256 "1d3d1206179fbb2b84b9c0a473a51ffd6fd7826fcfaa76a11a97ef2a209fee98"
  license "BSD-3-Clause"
  head "https://github.com/apptainer/apptainer.git", branch: "main"

  bottle do
    manifest_sha256 "7d8f7a6f3e2a46ba6b1d9be57f23b6121281125e3b7dc1154e6113dd739337c1"
    sha256 cellar: :any, arm64_linux:  "11ae2daa63daadd73641693f4894c2097b7fddb1e05cf7168cde0e72e244d6c6"
    sha256 cellar: :any, x86_64_linux: "b1842b89f169bb39a4da81869e3f6ac3ead1e89030b8ca7f5d433080a407925c"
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
