class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.8.tar.gz"
  sha256 "ae3dee9dfa8e590fd7ebf65060c376fb446700b705591fb645f0dd5997820be1"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3f3d2ce4a327dcf1c9beeb1fa294eb6d315270e69ffa69b0f6c53e5a0d3b6ce9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b871821f7146ba49274a247003066390a1556b33fbf4bd49c5537d9d200bd16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fcaa70409c0226174b426a9c354aac2771580d506940bc6d0279951bfe3ce343"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ed8cf66525f78603a8c4614e921d7caf902984736900d742ad220fe91063935"
    sha256 cellar: :any,                 arm64_linux:       "e1d5c553444cb200ad0411dcefef9b009b98cdac34457cf3c09ccf424f15f749"
    sha256 cellar: :any,                 x86_64_linux:      "3da8a8effe98f381a9d8f53762f1cdb91fc5c84a6fac90ec14f9ce2bc020c3d2"
  end

  deny_network_access!

  def install
    bin.mkdir

    # JIT only works on Intel (might work on Linux aarch64, but not Apple Silicon)
    ENV.append_to_cflags "-DNOJIT" unless Hardware::CPU.intel?

    system "make", "install", "-f", "NONWINDOWS/Makefile", "PREFIX=#{prefix}"
    man1.install Utils::Gzip.compress("man/zpaqfranz.1")
  end

  test do
    output = shell_output("#{bin}/zpaqfranz autotest")
    assert_match "ERROR 0", output
  end
end
