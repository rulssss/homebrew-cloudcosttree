class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a real, intentional non-SPDX (proprietary)
  # license, not a placeholder for "unknown."
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.27/cloudcosttree-darwin-arm64"
      sha256 "067f3e29c2db50d29349b6c64ba429d31c5b818c282a6ca4ee9b295c28e6ddc0"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.27/cloudcosttree-darwin-amd64"
      sha256 "f19027ed4d1a3c5a72f44c01f6b82524e7f448629dd4b43e3c3074bacb7220bb"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.27/cloudcosttree-linux-arm64"
      sha256 "1c1255d3fa06407d4a2c43c30742396c363a5e59655c7f1064e15cb9eb3c56ed"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.27/cloudcosttree-linux-amd64"
      sha256 "722c9cec95e743c6a8eaa53211392350158583c199b383e93853167573198458"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.27/prices.json"
    sha256 "d3f5b8de85d1dcdcaa131b7b7fbd23258a6917247c59dbab18666c76ed9be7fe"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
