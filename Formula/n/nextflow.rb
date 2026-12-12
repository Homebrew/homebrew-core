class Nextflow < Formula
  desc "Reproducible scientific workflows"
  homepage "https://nextflow.io"
  url "https://github.com/nextflow-io/nextflow/archive/refs/tags/v26.10.8.tar.gz"
  sha256 "8139925b850e049c4d2788d9d1b39949f979b48219a79ce996326154acffefce"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b76909d50b7db0024e43c5bb25b4ed74cf72f9f51735d19fa40a7257109f8168"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6eb02e59799773d27e3057f345f704116807ecb88f4ca6d11e84230cd82aa5a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "37c4e4ac489a98025be6e7dc5b54858fda14646ccec3d6d36f53cd6737da8a70"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0f6ecf950c4d15d9f90ec7bc51c6952af3eca871469432619406764cb08cdc18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb0a9e239c97775c1a483f562b279dd2ddf4907e7923eb7b32ecbe7f188d4ae6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0e53725cebd5ea5b07b88466560416515bb014f9c42a9cefd64dbf393ebf8337"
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
