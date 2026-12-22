class Tldx < Formula
  desc "Generate domain names from keywords and check their availability"
  homepage "https://tldx.brandonyoung.dev"
  url "https://github.com/brandonyoungdev/tldx/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "e9094b82beb0c9c7580f937886c8433fcf43f63287156b1fa9a445f9249b849d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e590e9f7842a2f570920e9718237ad7564602c324a71fa2f2965bf84ca19abd7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "709b32a230664d4f76db05771c89632c925a61a0262a4b4fb5caf4e2b2d91ac7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "709b32a230664d4f76db05771c89632c925a61a0262a4b4fb5caf4e2b2d91ac7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "709b32a230664d4f76db05771c89632c925a61a0262a4b4fb5caf4e2b2d91ac7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "96181c3228e0c36cc367eaf9b1049bb22b71ff03cdf86a4897378679bdf8183c"
    sha256 cellar: :any,                 x86_64_linux:      "0f3ea31eb80475358333e669ab7646ac979382088f0f01c61524e696b67775e0"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/brandonyoungdev/tldx/cmd.Version=#{version}")
    generate_completions_from_executable(bin/"tldx", shell_parameter_format: :cobra)
  end

  test do
    assert_match "brew.sh is not available", shell_output("#{bin}/tldx brew --tlds sh")

    assert_match version.to_s, shell_output("#{bin}/tldx --version")
  end
end
