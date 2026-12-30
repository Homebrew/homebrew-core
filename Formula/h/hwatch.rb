class Hwatch < Formula
  desc "Modern alternative to the watch command"
  homepage "https://github.com/blacknon/hwatch"
  url "https://github.com/blacknon/hwatch/archive/refs/tags/0.4.3.tar.gz"
  sha256 "380b3f7b37a595d553e5cd30846418fe8a098dcdaeecc9b2120afecabe970bd4"
  license "MIT"
  head "https://github.com/blacknon/hwatch.git", branch: "master"

  bottle do
    manifest_sha256 "faeae26e555f4b41d5abeab0aebdd71ba5d3b15ae66c59dfa801c43451b53ad6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "608e6d8676b433abbb5e3829087988769a986a054a9ba947c6da1d46fd54a9f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2542bdc09da550a34b0a130e9eba6aaa82e1d93b561df02b4bf1cc2bf4aa3506"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "90bb0b98345e22b338792fa752ab26d39584a73fbc6ce935bcbae84e54556321"
    sha256 cellar: :any,                 arm64_linux:       "13b98444a2664b405969ec19660271a6ba6fd66a35eceec3ec2931c502d7e154"
    sha256 cellar: :any,                 x86_64_linux:      "6f317312dd7ddcd34b2d34a9178273ecbc0813eaff0257d61c9b036e999e0e80"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "man/hwatch.1"
    generate_completions_from_executable(bin/"hwatch", "--completion")
  end

  test do
    with_test_process(bin/"hwatch", "--interval", "1", "date") do
      sleep 2
    end

    assert_match "hwatch #{version}", shell_output("#{bin}/hwatch --version")
  end
end
