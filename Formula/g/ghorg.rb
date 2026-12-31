class Ghorg < Formula
  desc "Quickly clone an entire org's or user's repositories into one directory"
  homepage "https://github.com/gabrie30/ghorg"
  url "https://github.com/gabrie30/ghorg/archive/refs/tags/v1.11.21.tar.gz"
  sha256 "5a3b499dd5e63b2012ebdb756c49ba82c3001302247134fb0a54bd63fac69151"
  license "Apache-2.0"
  head "https://github.com/gabrie30/ghorg.git", branch: "master"

  bottle do
    manifest_sha256 "e612b59541c7a66b583d3bda0e25abb5cd77e5214d9d49f5a197a4fc6b326f84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "415fbf52bfc47c22a33b87293f7be00800232e188cbec3d78866aab8a26b5fc2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "415fbf52bfc47c22a33b87293f7be00800232e188cbec3d78866aab8a26b5fc2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "415fbf52bfc47c22a33b87293f7be00800232e188cbec3d78866aab8a26b5fc2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "48319467edd92fd398680697991b43305ac7587471fd09e052f9d25345563bcb"
    sha256 cellar: :any,                 x86_64_linux:      "320ad6670933d707d801228367a82af804be0919325a969489be0aa79042568e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"ghorg", shell_parameter_format: :cobra)
  end

  test do
    assert_match "No clones found", shell_output("#{bin}/ghorg ls")
  end
end
