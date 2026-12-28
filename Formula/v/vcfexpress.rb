class Vcfexpress < Formula
  desc "Filter and format VCF/BCF files with JavaScript expressions"
  homepage "https://github.com/brentp/vcfexpress"
  url "https://github.com/brentp/vcfexpress/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "6cd2778169e908b8303de586b14bf965f85d30d985ac204b40cea1571f0d796f"
  license "MIT"
  head "https://github.com/brentp/vcfexpress.git", branch: "main"

  bottle do
    manifest_sha256 "4225b9c75cd023047207a295fd83df5982276e62f4845235b684e9cdf826453f"
    sha256 cellar: :any, arm64_golden_gate: "b54cc4b3567c73fe43c8937114af5e7f2ed7536c714d6188b4cdbd3db82aaa58"
    sha256 cellar: :any, arm64_tahoe:       "457b04d82a5bfef483ad8a9ef3f1837f1e3a74d6c5b883bdc0b847db240c1282"
    sha256 cellar: :any, arm64_sequoia:     "dc5e3daadcce24972bfcc58ab880c942fd35313651ae583088ba2e1780866e57"
    sha256 cellar: :any, arm64_linux:       "361dba4256c01e46eecd9451d7ef4a9e040f50ddd0491b1e6fab8f0f201d681c"
    sha256 cellar: :any, x86_64_linux:      "316f07ee00094b447fcfe100a048e412a4cd1ac24caabcbd711d55159cf2cf04"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  uses_from_macos "python" => :build
  uses_from_macos "bzip2"

  on_macos do
    depends_on xcode: ["15.0", :build] # for xcodebuild
  end

  on_linux do
    depends_on "lld" => :build
  end

  # Build V8 from source instead of downloading a pre-built library
  resource "v8" do
    url "https://static.crates.io/crates/v8/v8-158.1.0.crate"
    sha256 "9d75077d9df3edb43e4826380649c15c228af8f3d4b4fa1f9565341e8bff6d0f"

    livecheck do
      url "https://raw.githubusercontent.com/brentp/vcfexpress/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(/name = "v8"\nversion = "(\d+(?:\.\d+)+)"/i)
    end
  end

  # The `v8` crate omits `icudtl.dat`: https://github.com/denoland/rusty_v8/issues/2070
  resource "icu" do
    url "https://chromium.googlesource.com/chromium/deps/icu.git",
        revision: "2a51536dfb3b448bdf3dae70c782ea2879c90904"
    version "2a51536dfb3b448bdf3dae70c782ea2879c90904"

    livecheck do
      url "https://raw.githubusercontent.com/brentp/vcfexpress/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(%r{["']/chromium/deps/icu\.git["']\s*\+\s*["']@["']\s*\+\s*["'](\h+)["']}i)
      strategy :page_match do |page, regex|
        v8_version = page[/name = "v8"\nversion = "(\d+(?:\.\d+)+)"/i, 1]
        next if v8_version.blank?

        submodule_url = "https://api.github.com/repos/denoland/rusty_v8/contents/v8?ref=v#{v8_version}"
        submodule = Homebrew::Livecheck::Strategy.page_content(submodule_url)[:content]
        next if submodule.blank?

        commit = JSON.parse(submodule)["sha"]
        deps_url = "https://raw.githubusercontent.com/denoland/v8/#{commit}/DEPS"
        Homebrew::Livecheck::Strategy.page_content(deps_url)[:content]&.[](regex, 1)
      end
    end
  end

  resource "gn" do
    url "https://gn.googlesource.com/gn.git",
        revision: "938087829fcbcc8fd87835ee301dd522c7637685"
    version "938087829fcbcc8fd87835ee301dd522c7637685"

    livecheck do
      url "https://raw.githubusercontent.com/brentp/vcfexpress/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(/["']gn_version["']:\s*["']git_revision:(\h+)["']/i)
      strategy :page_match do |page, regex|
        v8_version = page[/name = "v8"\nversion = "(\d+(?:\.\d+)+)"/i, 1]
        next if v8_version.blank?

        submodule_url = "https://api.github.com/repos/denoland/rusty_v8/contents/v8?ref=v#{v8_version}"
        submodule = Homebrew::Livecheck::Strategy.page_content(submodule_url)[:content]
        next if submodule.blank?

        commit = JSON.parse(submodule)["sha"]
        deps_url = "https://raw.githubusercontent.com/denoland/v8/#{commit}/DEPS"
        Homebrew::Livecheck::Strategy.page_content(deps_url)[:content]&.[](regex, 1)
      end
    end
  end

  deny_network_access!

  def fetch
    v8_version = File.read("Cargo.lock")[/name = "v8"\nversion = "(\d+(?:\.\d+)+)"/i, 1]
    odie "Update `v8`, `icu` and `gn` resources for v8 #{v8_version}!" if resource("v8").version != v8_version

    resource("v8").stage(buildpath/"v8")
    File.open("Cargo.toml", "a") { |f| f.puts "[patch.crates-io]", 'v8 = { path = "v8" }' }
    system "cargo", "update", "--workspace"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    resource("icu").stage { (buildpath/"v8/third_party/icu/common").install "common/icudtl.dat" }
    resource("gn").stage(buildpath/"gn")
    cd "gn" do
      system "python3", "build/gen.py"
      system "ninja", "-C", "out", "gn"
    end

    # Avoid downloading pre-built Rust, libclang and Debian sysroots
    inreplace "v8/build.rs" do |s|
      s.gsub! "  download_rust_toolchain();\n  download_gcs_dep(\"third_party/llvm-libclang\");\n", ""
      s.gsub!(/^ +maybe_install_sysroot\("\w+"\);\n/, "")
      s.gsub! "use_sysroot=true", "use_sysroot=false"
    end

    llvm = Formula["llvm"]
    gn_args = {
      clang_version:              "\"#{llvm.version.major}\"",
      use_glib:                   false,
      use_lld:                    OS.linux?,
      v8_use_metagen:             false, # needs pre-built `llvm-libclang`
      # Temporal needs Rust crates which are not in the `v8` crate
      enable_rust:                false,
      enable_rust_cxx:            false,
      v8_enable_ecma402_icu4x:    false,
      v8_enable_temporal_support: false,
    }
    ENV["V8_FROM_SOURCE"] = "1"
    ENV["CLANG_BASE_PATH"] = llvm.opt_prefix
    ENV["LIBCLANG_PATH"] = llvm.opt_lib
    ENV["GN"] = buildpath/"gn/out/gn"
    ENV["GN_ARGS"] = gn_args.map { |k, v| "#{k}=#{v}" }.join(" ")
    ENV["NINJA"] = which("ninja")
    ENV["PYTHON"] = which("python3")
    ENV["DEVELOPER_DIR"] = ENV["HOMEBREW_DEVELOPER_DIR"] if OS.mac? # for xcodebuild when xcode-select is set to CLT
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"in.vcf").write <<~EOS
      ##fileformat=VCFv4.2
      ##contig=<ID=chr1,length=1000>
      ##INFO=<ID=DP,Number=1,Type=Integer,Description="Depth">
      #CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO
      chr1\t100\trs1\tA\tG\t50\tPASS\tDP=5
      chr1\t200\trs2\tC\tT\t50\tPASS\tDP=40
      chr1\t300\trs3\tG\tA\t50\tPASS\tDP=60
    EOS

    system bin/"vcfexpress", "filter", "-e", "variant.info('DP') > 30",
           "--template", "${variant.id}\\t${variant.start}", "-o", "out.tsv", "in.vcf"
    assert_equal "rs2\t199\nrs3\t299\n", (testpath/"out.tsv").read

    assert_match version.to_s, shell_output("#{bin}/vcfexpress --version")
  end
end
