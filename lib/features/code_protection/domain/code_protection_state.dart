enum CodeProtectionTab {
  obfuscation,
  secrets,
}

class CodeProtectionState {
  final CodeProtectionTab selectedTab;
  final bool showDetails;

  const CodeProtectionState({
    this.selectedTab = CodeProtectionTab.obfuscation,
    this.showDetails = true,
  });

  CodeProtectionState copyWith({
    CodeProtectionTab? selectedTab,
    bool? showDetails,
  }) {
    return CodeProtectionState(
      selectedTab: selectedTab ?? this.selectedTab,
      showDetails: showDetails ?? this.showDetails,
    );
  }
}
