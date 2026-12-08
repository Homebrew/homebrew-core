class Baml < Formula
  desc "Programming language for agents"
  homepage "https://boundaryml.com/"
  url "https://github.com/BoundaryML/baml/archive/refs/tags/baml-wrapper-0.4.1.tar.gz"
  sha256 "c577dc73dcdc69c287116fe5480d39f4ba84d61226e19e326c39207f8ed826c5"
  license "Apache-2.0"
  head "https://github.com/BoundaryML/baml.git", branch: "canary"

  livecheck do
    url :stable
    regex(/^baml-wrapper[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d1541675a552754c1019881dc235255b59c86c41e2db9d9686b004631093c728"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b908e88f8265bc7cae165d55e9b88e47a5d6255a710033a08a915f04f96b0d6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cad0e3cecad999c47a5bad277507f6005dbce5bdbbefe19419f800747ac16b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ffaae3f0e9e17450e0b677586362b27304a7ca36df9065aa8f7a476e04be235"
    sha256 cellar: :any,                 arm64_linux:       "aa4f8bd2b462b31c6dd0590f7041dac40e1a671d899c1734576f0f3860b83736"
    sha256 cellar: :any,                 x86_64_linux:      "5bbcad4fbadf80034825dc7ec77856d3a2cd02d8614a2b12e32f626e88c8a020"
  end

  depends_on "cmake" => :build
  depends_on "python@3.15" => :build # For build script
  depends_on "rust" => :build

  # Create missing output directories when packaging the wrapper.
  patch do
    url "https://github.com/BoundaryML/baml/commit/666885a7b9ae4f75db9062091b5d6d07cbebb86f.patch?full_index=1"
    sha256 "bc3166312ac861bc0b280e7977b83f137fc37525ac27a3a8ad36681fb5495047"
    type :backport
    resolves "https://github.com/BoundaryML/baml/pull/5664"
  end

  allow_network_access! :test

  def fetch
    cd "baml_language/crates" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    commit = build.head? ? Utils.git_head : Utils::Git.get_tar_commit_id(cached_download)
    ENV["BAML_GIT_SHA"] = commit
    # Build the pack host from source instead of downloading a release binary.
    %w[baml_cli baml_pack_host].each do |crate|
      system "cargo", "install", *std_cargo_args(
        path: "baml_language/crates/#{crate}",
        root: buildpath/"build",
      )
    end
    system python3, "baml_language/wrapper/build",
                   "--cli", buildpath/"build/bin/baml-cli",
                   "--pack-host", buildpath/"build/bin/baml-pack-host",
                   "--output", bin/"baml", "--no-self-update"
  end

  test do
    ENV["BAML_HOME"] = testpath/"baml-home"
    ENV.delete "BAML_VERSION"

    system bin/"baml", "toolchain", "use", "--global", "canary"
    shell_output("#{bin}/baml run -e 'baml.sys.exit(42)'", 42)
    checksum = (bin/"baml").sha256
    shell_output("#{bin}/baml self update 2>&1", 1)
    assert_equal checksum, (bin/"baml").sha256
  end
end
