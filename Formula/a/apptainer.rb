class Apptainer < Formula
  desc "Application container and unprivileged sandbox platform for Linux"
  homepage "https://apptainer.org/"
  url "https://github.com/apptainer/apptainer/releases/download/v1.6.0/apptainer-1.6.0.tar.gz"
  sha256 "1d3d1206179fbb2b84b9c0a473a51ffd6fd7826fcfaa76a11a97ef2a209fee98"
  license "BSD-3-Clause"
  head "https://github.com/apptainer/apptainer.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "8a47d7285c198b1ae70d051cc3e9bf13428f0203c0481460abcbb840322c72f2"
    sha256 cellar: :any, arm64_linux:  "6f2b5c7119ab40712dec2149d33646a79f9f51b7709b83951c0af2f5068fc43c"
    sha256 cellar: :any, x86_64_linux: "b689135e50e3ddae1ef82575396728b723aab9b13a17516d0a8a2cad5380ac4f"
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
