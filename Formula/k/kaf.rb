class Kaf < Formula
  desc "Modern CLI for Apache Kafka"
  homepage "https://github.com/birdayz/kaf"
  url "https://github.com/birdayz/kaf/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "5e060aa5843aacd513733b4feb384de45711abf838c298eb646c6aab5c9ac1ab"
  license "Apache-2.0"
  head "https://github.com/birdayz/kaf.git", branch: "master"

  bottle do
    manifest_sha256 "561f1133c0738d031fc950fe1d6a048314c0d15268f55c8db144c050b044c8a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "98c8022938da8aba46d6377d6a4e9e21d05d89ad18b9ece1249008437e58fae0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd7d1898b70cebbefe9dbfd085dda15243ceb30dd57ee8554cbf6de116fc8811"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be9217f82db492d78a332521f242151cd6fadc99c20f0a1134bad5bad6ea7cbb"
    sha256 cellar: :any,                 arm64_linux:       "9ab7781a6a82db18c4158dc6af3c65ef320bc2b9955c9b3fcd4257a4dd50356c"
    sha256 cellar: :any,                 x86_64_linux:      "14143e52db3428665974dcb6b235099c30c7de6fffc03627634b1313a3b63006"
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
