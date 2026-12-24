class Lima < Formula
  desc "Linux virtual machines"
  homepage "https://lima-vm.io/"
  url "https://github.com/lima-vm/lima/archive/refs/tags/v2.3.2.tar.gz"
  sha256 "cf526bf8ae3d2afbbdbfe919ac60f0bdefff4b865de193ab2ccccb3a8be4ca14"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/lima-vm/lima.git", branch: "master"

  bottle do
    manifest_sha256 "af1b09e29993107fc13301352c04bfbdd93ac1318885f6f82e767579a99a4664"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9723b03733a6cf6606c3c814ebe510b91bde023cbf6036ff33bff30426711989"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "438522d5c530be1324296ef52ba9413f375d9f5fb9a277fade8af2475aef4fc6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1cb06dfafe8cb2dab269c2c8b706bb3792036f56ce60835c087398f6b7d9ff2"
    sha256 cellar: :any,                 arm64_linux:       "00c8d46582f98ebce8b2c13225b94a3f4d221c1ed3d458fc2a9f8435a47cde15"
    sha256 cellar: :any,                 x86_64_linux:      "c37742959f336755e53743c7c97fba65321c8ed58cc319bf872af86d8b5422ee"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "qemu"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # make (default):              build everything
    # make native:                 build core + native guest agent
    # make additional-guestagents: build non-native guest agents
    if build.head?
      system "make", "native"
    else
      # VERSION has to be explicitly specified when building from tar.gz, as it does not contain git tags
      system "make", "native", "VERSION=#{version}"
    end

    bin.install Dir["_output/bin/*"]
    libexec.install Dir["_output/libexec/*"]
    share.install Dir["_output/share/*"]

    # Install shell completions
    generate_completions_from_executable(bin/"limactl", shell_parameter_format: :cobra)
  end

  def caveats
    # since lima 1.1
    <<~EOS
      The guest agents for non-native architectures are now provided in a separate formula:
        brew install lima-additional-guestagents
    EOS
  end

  test do
    info = JSON.parse shell_output("#{bin}/limactl info")
    # Verify that the VM drivers are compiled in
    assert_includes info["vmTypes"], "qemu"
    assert_includes info["vmTypes"], "vz" if OS.mac?
    # Verify that the template files are installed
    template_names = info["templates"].map { |x| x["name"] }
    assert_includes template_names, "default"
  end
end
