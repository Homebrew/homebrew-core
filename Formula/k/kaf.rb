class Kaf < Formula
  desc "Modern CLI for Apache Kafka"
  homepage "https://github.com/birdayz/kaf"
  url "https://github.com/birdayz/kaf/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "5e060aa5843aacd513733b4feb384de45711abf838c298eb646c6aab5c9ac1ab"
  license "Apache-2.0"
  head "https://github.com/birdayz/kaf.git", branch: "master"

  bottle do
    manifest_sha256 "0abb34fbd64ca17cd496c0ad428ba8267cb850d68c2cff45d32cc9655755f3e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e053748ede25fbc0c71e942842f7e78829a6d0fc18113e96c1c756960e1fb9e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca55afe9d549bc18b12c10c6df7789996d411ce1ca0a5ed34ce7df422dc0d3f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca55afe9d549bc18b12c10c6df7789996d411ce1ca0a5ed34ce7df422dc0d3f8"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "ca55afe9d549bc18b12c10c6df7789996d411ce1ca0a5ed34ce7df422dc0d3f8"
    sha256 cellar: :any_skip_relocation, sonoma:            "bd74e7cc23e0868a5cd22aa2531b47d990067477b85d630bccbdba70594e238a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7cc88b6d60e64066ca9558378b9337937d96f609d532b5aca5e822078b0805df"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3d8d96547b6a6125b3af63f366c78bcc8cba07c81760683547505dd5a0e61f73"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/kaf-cli")

    system bin/"kaf", "generate", "man", man1
    generate_completions_from_executable(bin/"kaf", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kaf --version")

    system bin/"kaf", "config", "add-cluster", "local", "-b", "localhost:9092"
    system bin/"kaf", "config", "use-cluster", "local"
    assert_equal "local\n", shell_output("#{bin}/kaf config current-context")
  end
end
