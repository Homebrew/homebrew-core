class TwoMs < Formula
  desc "Detect secrets in files and communication platforms"
  homepage "https://github.com/Checkmarx/2ms"
  url "https://github.com/Checkmarx/2ms/archive/refs/tags/v5.5.0.tar.gz"
  sha256 "bad23605777320752dc96b73ea914dffa6cbe968ddcf4518287a5c4b35e75ed8"
  license "Apache-2.0"
  head "https://github.com/Checkmarx/2ms.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "cd9d46f998b18aeef076d333bb7d3cfa3976d078716129e1ada42846f01b19d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "012ca37ed891e021495546a6505aec857ae3911c26fc0bab4c7126a40636b3b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a154238707ecbd87800e1830fe05264dc9110e245dc2e66e9f1da8896fb83b7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5c69a4c16c6ea8516d7a9e3e449d053ea1ecbfeb34dfa361f7c42950c6e2ee1c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "507e2005a0ddef06d4efeecf660be6fa29660d9d7f95512ff98f7356ca1ab23f"
    sha256 cellar: :any,                 x86_64_linux:      "0c770203858b422542ff2a0d6a42fe2a5a83fcd45a6a46c6352dc267b45deb0d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/checkmarx/2ms/v#{version.major}/cmd.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"2ms"), "main.go"
    generate_completions_from_executable(bin/"2ms", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/2ms --version")

    (testpath/"secret_test.txt").write <<~EOS
      "client_secret" : "6da89121079f83b2eb6acccf8219ea982c3d79bccc3e9c6a85856480661f8fde",
    EOS

    output = shell_output("#{bin}/2ms filesystem --path #{testpath}/secret_test.txt --validate", 2)
    assert_match "Detected a Generic API Key", output
  end
end
