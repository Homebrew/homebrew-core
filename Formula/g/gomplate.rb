class Gomplate < Formula
  desc "Command-line Golang template processor"
  homepage "https://gomplate.ca/"
  url "https://github.com/hairyhenderson/gomplate/archive/refs/tags/v5.3.2.tar.gz"
  sha256 "f38076957cc5f086a8a79cd595c4d4326ff6b6019c0e6de2392b987a61d4a61f"
  license "MIT"
  head "https://github.com/hairyhenderson/gomplate.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c172a463dd1790a12fd2cbff0cb576befa6487cbafbf6b1b2a347b322c74e464"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "408316f961e237ad607dbda1c1ee3145e2804397ee535f60e6bf5786ff037711"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82ea906d1c17c6907efb372d4474579af05d44fbace724e1caa08d5c98355521"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "67afcf28149cd8f416923073e4570e346a86bc1fa37a2a4d668728247fff13da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a14fa005dd4491f9e86920dd698e5bf18d00c2121d07aeef4a2f83cc3dbb7efc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "81edb584a96e66cfce3864d45b5cab158ec600dd29444419b88beeacd67ba145"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build", "VERSION=#{version}"
    bin.install "bin/gomplate"
    generate_completions_from_executable(bin/"gomplate", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/gomplate --version")
    assert_equal "gomplate version #{version}", output.chomp

    test_template = <<~EOS
      {{ range ("foo:bar:baz" | strings.SplitN ":" 2) }}{{.}}
      {{end}}
    EOS

    expected = <<~EOS
      foo
      bar:baz
    EOS

    assert_match expected, pipe_output(bin/"gomplate", test_template, 0)
  end
end
