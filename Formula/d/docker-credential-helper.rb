class DockerCredentialHelper < Formula
  desc "Platform keystore credential helper for Docker"
  homepage "https://github.com/docker/docker-credential-helpers"
  url "https://github.com/docker/docker-credential-helpers/archive/refs/tags/v0.9.14.tar.gz"
  sha256 "21c950f59d857354f64b72cd4f33686c9714f1b6a6574e4f65afaec1f8c7210a"
  license "MIT"
  head "https://github.com/docker/docker-credential-helpers.git", branch: "main"

  bottle do
    manifest_sha256 "12fe545070e3fe3930d0b9cdd609df9a4c8f4277620e31abb2446b53ee07a5b8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "400b4ed9158ab4e7fe66efa23fc3b0f7c137ff12dba231cad2341f38d11ed66e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26957a8a6977750d17015e7793110d02a228462897adcf9809c6ce62970945c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71dc7901fb610942ee76ad8f0297e2bb0d69acd6bccd393959812b3aea9adc2e"
    sha256 cellar: :any,                 arm64_linux:       "9d7b8ae12d55dcc6641188cfdbf646d4af71e3c40e781f864d6dd42904fe7091"
    sha256 cellar: :any,                 x86_64_linux:      "5f109a341be75414b7e10d7c5a8aaa4d4fd7a667243359a8fe614942098acbee"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "glib"
    depends_on "libsecret"
  end

  deny_network_access!

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    if OS.mac?
      system "make", "osxkeychain"
      bin.install "bin/build/docker-credential-osxkeychain"
    else
      system "make", "secretservice"
      bin.install "bin/build/docker-credential-secretservice"
    end
    system "make", "pass"
    bin.install "bin/build/docker-credential-pass"
  end

  test do
    if OS.mac?
      run_output = shell_output("#{bin}/docker-credential-osxkeychain", 1)
      assert_match "Usage: docker-credential-osxkeychain", run_output
    else
      run_output = shell_output("#{bin}/docker-credential-secretservice list", 1)
      assert_match "Cannot autolaunch D-Bus without X11", run_output
    end
    run_output = shell_output("#{bin}/docker-credential-pass list")
    assert_match "{}", run_output
  end
end
