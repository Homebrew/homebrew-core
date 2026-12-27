class Gomplate < Formula
  desc "Command-line Golang template processor"
  homepage "https://gomplate.ca/"
  url "https://github.com/hairyhenderson/gomplate/archive/refs/tags/v5.3.3.tar.gz"
  sha256 "8e7efd70391cda42b2a74c18ea51830655c849d2b78601ba22cff2536c762c6a"
  license "MIT"
  head "https://github.com/hairyhenderson/gomplate.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "afd2989e463ec9a20764132b8312f32514de0438e32a273a2283f8f8b6538f55"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c744cdd41bb3ba1d7c1586cfcc78524293619a99e13568f28e82fa165b4de23"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b38cb707699aa84578c69799e1a9eb807f232bce3992c9c33c8acde767084f83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1b8b28c2f270bb0fe80c56610f204bf6a52e38601373a1c7b3a201588f8fb86"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "456ebd88dce079c07de41b4e344fe61504da768137a3094bd9dbed89eeaa041e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "93ed925d24af45c8cda82f9abb4d3fd8ff4a4acb2f10dcab33fb71b20fca77b3"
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
