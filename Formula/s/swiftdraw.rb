class Swiftdraw < Formula
  desc "Convert SVG into PDF, PNG, JPEG or SF Symbol"
  homepage "https://github.com/swhitty/SwiftDraw"
  url "https://github.com/swhitty/SwiftDraw/archive/refs/tags/0.31.0.tar.gz"
  sha256 "e65abde54599ee1f2f82d358b37e7c9424527573c4ba324b1ec52d00e623cb6c"
  license "Zlib"
  head "https://github.com/swhitty/SwiftDraw.git", branch: "main"

  bottle do
    manifest_sha256 "de66022786f6b9095e6144d8e15fd179f73b653ad8f7ade335357c32530bdb1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7dd3fea325a7db10ba1386992c116a58babf932b74f78c1ef5b4446531d699b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "215f5b37cdb1e68c4657a19cef780a522fddc7b9a0a38754fc4694412e03d382"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34afadfce33c540d3bde09516a5b6a1aeca986c6f1c75120e61393937e0871a5"
    sha256 cellar: :any,                 arm64_linux:       "019b749cd7315b55bf7365986eb072ac679caed38cfc9af431004b9d50f53db5"
    sha256 cellar: :any,                 x86_64_linux:      "3ae5d67fcae519213fdeb50c06e2cdbf4de3c48a0bd56592bf2f9b6c036c326f"
  end

  uses_from_macos "swift" => :build
  uses_from_macos "libxml2"

  on_macos do
    depends_on xcode: ["16.0", :build]
  end

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    args = std_swift_args
    if OS.linux?
      # Swift 6.4+ bypasses Homebrew's linker shim.
      args += ENV["HOMEBREW_LIBRARY_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-L#{it}"] } +
              ENV["HOMEBREW_RPATH_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-rpath", "-Xlinker", it] }
    end
    system "swift", "build", *args
    bin.install ".build/release/swiftdrawcli" => "swiftdraw"
  end

  test do
    (testpath/"fish.svg").write <<~SVG
      <?xml version="1.0" encoding="utf-8"?>
      <svg version="1.1" xmlns="http://www.w3.org/2000/svg" width="160" height="160">
        <path d="m 80 20 a 50 50 0 1 0 50 50 h -50 z" fill="pink" stroke="black" stroke-width="2" transform="rotate(45, 80, 80)"/>
      </svg>
    SVG
    system bin/"swiftdraw", testpath/"fish.svg", "--format", "sfsymbol"
    assert_path_exists testpath/"fish-symbol.svg"
  end
end
