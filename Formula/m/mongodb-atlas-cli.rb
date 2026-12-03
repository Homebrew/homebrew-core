class MongodbAtlasCli < Formula
  desc "Atlas CLI enables you to manage your MongoDB Atlas"
  homepage "https://www.mongodb.com/docs/atlas/cli/stable/"
  url "https://github.com/mongodb/mongodb-atlas-cli/archive/refs/tags/v1.60.2.tar.gz"
  sha256 "ff13f3b4c44c383f7081e1b5e1d3e5f43d659f6d8b81db423e8c8527f920e478"
  license "Apache-2.0"
  head "https://github.com/mongodb/mongodb-atlas-cli.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "33f9871a380e7482b16fa38f751a0cfe75c3cebfb07d158fa12aec6a864bbf14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59e8bfae19b2acd29f91c3b937aed148c3e833d111b3adb23ec66e04dd006a11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d66da7ad822035bfd68aba17e9d6db711dc9ad1e96bcfcd8f5e3524ed78fb31c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a781480ce4a5da7e729de56491b1ae95d40788b3df94001c356784e21ad56603"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a9ab233ceab5d9c3e654024400bef5750bcb00e0bb92c5ea22caa557f3ca2e5e"
    sha256 cellar: :any,                 x86_64_linux:      "2b214267b82af4277fe540b26cb01a0a2d990f7f09ee1744a8a7475e3f228ad8"
  end

  depends_on "go" => :build
  depends_on "mongosh"

  conflicts_with "atlas", "nim", because: "both install `atlas` executable"

  # `test do` block expects an `unauthorized` error from cloud.mongodb.com
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["ATLAS_VERSION"] = version.to_s
    ENV["MCLI_GIT_SHA"] = "homebrew-release"

    system "make", "build"
    bin.install "bin/atlas"

    generate_completions_from_executable(bin/"atlas", shell_parameter_format: :cobra)
  end

  test do
    assert_match "atlascli version: #{version}", shell_output("#{bin}/atlas --version")
    assert_match "Error: unauthorized", shell_output("#{bin}/atlas projects ls 2>&1", 1)
    assert_match "PROFILE NAME", shell_output("#{bin}/atlas config ls")
  end
end
