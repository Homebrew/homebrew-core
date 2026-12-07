class HelmAT3 < Formula
  desc "Kubernetes package manager"
  homepage "https://helm.sh/"
  url "https://github.com/helm/helm.git",
      tag:      "v3.22.2",
      revision: "408a02119ceab973b89c93f17bd2b00400dc9ae5"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(3(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f154a42a56bc34e6dedfe856035342ba3510acd6e7f939a64a9f1d1c4dcda56c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af44901a4bbd902ce538127bd364f3d850b9b4c69380079a147ac19b1519d0a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af447102c37545cf85cee86e13d3f0bc31d5c5fa95d30c977deaf65424a8c71c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5eacb53e46d6011e3b8559abbdfeaad95f1c5be6963aa60c5d3a88cc0008b0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c282c5fe201a9833d168431e90ce6ecc4a4782d55c3f8b7c2b14fd531adcab53"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "92cdb21bff716af041b37125ca77edff53b7ce8bedb765d6841a1be026685200"
  end

  keg_only :versioned_formula

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build"
    bin.install "bin/helm"

    mkdir "man1" do
      system bin/"helm", "docs", "--type", "man"
      man1.install Dir["*"]
    end

    generate_completions_from_executable(bin/"helm", shell_parameter_format: :cobra)
  end

  test do
    system bin/"helm", "create", "foo"
    assert File.directory? testpath/"foo/charts"

    version_output = shell_output("#{bin}/helm version 2>&1")
    assert_match "GitCommit:\"#{stable.specs[:revision]}\"", version_output
    assert_match "Version:\"v#{version}\"", version_output
  end
end
