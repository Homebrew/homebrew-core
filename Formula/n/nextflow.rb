class Nextflow < Formula
  desc "Reproducible scientific workflows"
  homepage "https://nextflow.io"
  url "https://github.com/nextflow-io/nextflow/archive/refs/tags/v26.10.9.tar.gz"
  sha256 "c178286d03af4d7433d80acecc1d3515d25efe1e9b2591d11c5dae46d375a4ef"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a9c731e673fb405c1d115d568b2a5ce6972636c2162109a2923f38c9a571f13a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8804a302eb828c1b25a9d30a34320ccb6173e16d9a888e51160f34d5baa821e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "341744d48d47918abc953a3eed55897bf23c8c3545b22bcea29d9af0ed915ed4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0f1effcd3f1b7b3b1aff4d193ce8adaa9cecbd959c0f1dd1e3bf17abc96b016"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6e83822db1cbd80b4229384371b5bcbc0ba25acc258927c63ce901b5090c4264"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "56bc8999691407ad68367497aed43a285a75deb92be2f49f44031ad13bf06028"
  end

  depends_on "gradle" => :build
  # TODO: Switch back to `openjdk` once Nextflow supports JDK 27: 26.04.6 documents
  # "Java 17 (or later, up to 26)" and fails with "Unsupported class file major version 71".
  # https://www.nextflow.io/docs/latest/install.html#requirements
  depends_on "openjdk@25"

  allow_network_access! :build

  def install
    ENV["BUILD_PACK"] = "1"

    system "gradle", "pack", "--no-daemon", "-x", "test"
    libexec.install "build/releases/nextflow-#{version}-dist" => "nextflow"

    (bin/"nextflow").write_env_script libexec/"nextflow", Language::Java.overridable_java_home_env("25")
  end

  test do
    (testpath/"hello.nf").write <<~NF
      process hello {
        publishDir "results", mode: "copy"

        output:
        path "hello.txt"

        script:
        """
        echo 'Hello!' > hello.txt
        """
      }
      workflow {
        hello()
      }
    NF

    system bin/"nextflow", "run", "hello.nf"

    assert_path_exists testpath/"results/hello.txt"
    assert_match "Hello!", (testpath/"results/hello.txt").read
  end
end
