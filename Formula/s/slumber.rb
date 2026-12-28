class Slumber < Formula
  desc "Terminal-based HTTP/REST client"
  homepage "https://slumber.lucaspickering.me/"
  url "https://github.com/LucasPickering/slumber/archive/refs/tags/v5.4.5.tar.gz"
  sha256 "9741d711a73a322a0a3ec95a419d4c2f5ff064d8321953574361f6cb617a85de"
  license "MIT"
  head "https://github.com/LucasPickering/slumber.git", branch: "master"

  bottle do
    manifest_sha256 "f7fc3c850e56d5863805a45e03f59c8a9d381e855a1e5064adc3f05dbdcef1bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a03ab32ec867ede909a765b9ac89520aef39632846eca5254934c71e8a29276"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ff24e93aeae2fd6f2379ae9f96ee697508101dcd8e526969dcda6328df08c18e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f726e2f87275f901ff8e76587b3d6924820e980724839d1e25d4d0f7d2480f53"
    sha256 cellar: :any,                 arm64_linux:       "cc0e619a21093f427fc7ddaed010f7b969dd07f6d521c2a804ae3e00a8e23bff"
    sha256 cellar: :any,                 x86_64_linux:      "32ef1c32f81663622bd6bdb5054af02d0fabb61c2913ba2278d900ad32ae48de"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"slumber", shell_parameter_format: :clap)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/slumber --version")

    system bin/"slumber", "new"
    assert_match <<~YAML, (testpath/"slumber.yml").read
      profiles:
        example:
          name: Example Profile
          data:
            host: https://my-host
    YAML
  end
end
