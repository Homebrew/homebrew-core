class Lima < Formula
  desc "Linux virtual machines"
  homepage "https://lima-vm.io/"
  url "https://github.com/lima-vm/lima/archive/refs/tags/v2.3.1.tar.gz"
  sha256 "5749c82356f6e6daedd1490b56ec74351df724789ba81c80eaee5b2e0e96bb99"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/lima-vm/lima.git", branch: "master"

  bottle do
    manifest_sha256 "06b0f12b9e9c7783610670523621c48dec53aa2196b5b75ac738818fd393b561"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b16906fdc5eac55e06174467f34cbd9ec8ec3fbb568f54f82392b6ef85b3282"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "744c7e0b30b4d3db3c6799617335e626c8f2169edbceb947a8336074c8c056c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "69a7f28b414a1ab18cc3a2fd47671016f18655440c65bad44cf6bcdcf5fd3b2c"
    sha256 cellar: :any,                 arm64_linux:       "f03002c02664dda491cca67d3ba76cb817e38f4685da4f7790e8f8b5cbbb9505"
    sha256 cellar: :any,                 x86_64_linux:      "8a0d6e16bf3d9e00ae33b588cbb8e04ec3ed053c7b9ac781c63e89f57e5c04b8"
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
