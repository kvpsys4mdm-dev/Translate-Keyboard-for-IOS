import React, { Component } from 'react';
import {
  AppRegistry,
  View,
  Text,
  TextInput,
  TouchableOpacity,
  ScrollView,
  StyleSheet,
  Share,
} from 'react-native';

const LANGUAGES = [
  { code: 'Autodetect', label: 'Auto' },
  { code: 'en', label: 'English' },
  { code: 'es', label: 'Spanish' },
  { code: 'fr', label: 'French' },
  { code: 'de', label: 'German' },
  { code: 'it', label: 'Italian' },
  { code: 'pt', label: 'Portuguese' },
  { code: 'zh-CN', label: 'Chinese' },
  { code: 'ja', label: 'Japanese' },
  { code: 'ko', label: 'Korean' },
  { code: 'ar', label: 'Arabic' },
  { code: 'hi', label: 'Hindi' },
];

export default class App extends Component {
  state = {
    sourceLang: 'Autodetect',
    targetLang: 'es',
    customSource: '',
    customTarget: '',
    topText: '',
    bottomText: '',
    status: 'Type in either box to auto-translate',
    copiedBox: '',
  };

  timer = null;

  handleTextChange = (box, value) => {
    this.setState({ [box]: value, copiedBox: '' });
    clearTimeout(this.timer);

    if (!value.trim()) {
      this.setState({
        topText: '',
        bottomText: '',
        status: 'Type in either box to auto-translate',
      });
      return;
    }

    this.timer = setTimeout(() => {
      this.translate(box, value);
    }, 500);
  };

  translate = async (editedBox, text) => {
    const src = (this.state.customSource.trim() || this.state.sourceLang);
    const tgt = (this.state.customTarget.trim() || this.state.targetLang);

    const from = editedBox === 'topText' ? src : tgt;
    const to = editedBox === 'topText' ? tgt : src;

    if (to === 'Autodetect') {
      this.setState({ status: 'Pick a specific target language (not Auto)' });
      return;
    }

    this.setState({ status: 'Translating...' });

    try {
      const url =
        'https://api.mymemory.translated.net/get?q=' +
        encodeURIComponent(text.slice(0, 450)) +
        '&langpair=' +
        encodeURIComponent(from + '|' + to);

      const res = await fetch(url);
      const data = await res.json();
      const translated =
        data && data.responseData && data.responseData.translatedText
          ? data.responseData.translatedText
          : '';

      if (!translated) {
        this.setState({ status: 'No translation returned. Try another code.' });
        return;
      }

      const otherBox = editedBox === 'topText' ? 'bottomText' : 'topText';
      this.setState({
        [otherBox]: translated,
        status: 'Translated (' + from + ' -> ' + to + ')',
      });
    } catch (err) {
      this.setState({ status: 'Network error. Check connection and retry.' });
    }
  };

  copyBox = async (boxName) => {
    const text = this.state[boxName];
    if (!text) return;

    try {
      // Uses Expo Clipboard if available in the CodeHS Expo runtime
      const Clipboard = require('expo-clipboard');
      if (Clipboard && Clipboard.setStringAsync) {
        await Clipboard.setStringAsync(text);
        this.setState({ copiedBox: boxName });
        return;
      }
    } catch (e) {}

    // Fallback: opens the native iOS/Android sheet (includes Copy)
    await Share.share({ message: text });
  };

  swapLanguages = () => {
    this.setState((prev) => ({
      sourceLang: prev.targetLang,
      targetLang: prev.sourceLang === 'Autodetect' ? 'en' : prev.sourceLang,
      customSource: prev.customTarget,
      customTarget: prev.customSource,
      topText: prev.bottomText,
      bottomText: prev.topText,
      copiedBox: '',
    }));
  };

  renderChips = (selected, onPick) => (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.chipRow}>
      {LANGUAGES.map((lang) => {
        const active = selected === lang.code;
        return (
          <TouchableOpacity
            key={lang.code}
            style={[styles.chip, active && styles.chipActive]}
            onPress={() => onPick(lang.code)}
          >
            <Text style={[styles.chipText, active && styles.chipTextActive]}>
              {lang.label}
            </Text>
          </TouchableOpacity>
        );
      })}
    </ScrollView>
  );

  render() {
    const {
      sourceLang,
      targetLang,
      customSource,
      customTarget,
      topText,
      bottomText,
      status,
      copiedBox,
    } = this.state;

    return (
      <ScrollView contentContainerStyle={styles.container}>
        <Text style={styles.title}>Two-Way Auto Translator</Text>
        <Text style={styles.status}>{status}</Text>

        <View style={styles.card}>
          <View style={styles.cardHeader}>
            <Text style={styles.label}>Box 1 ({customSource || sourceLang})</Text>
            <TouchableOpacity
              style={styles.copyBtn}
              onPress={() => this.copyBox('topText')}
            >
              <Text style={styles.copyBtnText}>
                {copiedBox === 'topText' ? 'Copied' : 'Copy'}
              </Text>
            </TouchableOpacity>
          </View>
          {this.renderChips(sourceLang, (code) =>
            this.setState({ sourceLang: code, customSource: '' })
          )}
          <TextInput
            style={styles.codeInput}
            placeholder="Or enter any ISO code (e.g. ru, vi, tr, sv)"
            placeholderTextColor="#6b7280"
            value={customSource}
            autoCapitalize="none"
            onChangeText={(val) => this.setState({ customSource: val })}
          />
          <TextInput
            style={styles.textBox}
            multiline
            selectable
            placeholder="Type or paste text in any language..."
            placeholderTextColor="#6b7280"
            value={topText}
            onChangeText={(val) => this.handleTextChange('topText', val)}
          />
        </View>

        <TouchableOpacity style={styles.swapBtn} onPress={this.swapLanguages}>
          <Text style={styles.swapBtnText}>Swap Languages & Boxes</Text>
        </TouchableOpacity>

        <View style={styles.card}>
          <View style={styles.cardHeader}>
            <Text style={styles.label}>Box 2 ({customTarget || targetLang})</Text>
            <TouchableOpacity
              style={styles.copyBtn}
              onPress={() => this.copyBox('bottomText')}
            >
              <Text style={styles.copyBtnText}>
                {copiedBox === 'bottomText' ? 'Copied' : 'Copy'}
              </Text>
            </TouchableOpacity>
          </View>
          {this.renderChips(
            targetLang,
            (code) =>
              code !== 'Autodetect' &&
              this.setState({ targetLang: code, customTarget: '' })
          )}
          <TextInput
            style={styles.codeInput}
            placeholder="Or enter any target ISO code (e.g. pl, nl, th)"
            placeholderTextColor="#6b7280"
            value={customTarget}
            autoCapitalize="none"
            onChangeText={(val) => this.setState({ customTarget: val })}
          />
          <TextInput
            style={styles.textBox}
            multiline
            selectable
            placeholder="Translation appears here (or type here to translate back)..."
            placeholderTextColor="#6b7280"
            value={bottomText}
            onChangeText={(val) => this.handleTextChange('bottomText', val)}
          />
        </View>
      </ScrollView>
    );
  }
}

const styles = StyleSheet.create({
  container: {
    flexGrow: 1,
    paddingTop: 52,
    paddingBottom: 32,
    paddingHorizontal: 16,
    backgroundColor: '#0f172a',
  },
  title: {
    color: '#f8fafc',
    fontSize: 22,
    fontWeight: '700',
  },
  status: {
    color: '#94a3b8',
    fontSize: 13,
    marginTop: 4,
    marginBottom: 14,
  },
  card: {
    backgroundColor: '#1e293b',
    borderRadius: 14,
    padding: 12,
  },
  cardHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 8,
  },
  label: {
    color: '#e2e8f0',
    fontSize: 14,
    fontWeight: '600',
  },
  copyBtn: {
    backgroundColor: '#2563eb',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 8,
  },
  copyBtnText: {
    color: '#ffffff',
    fontSize: 12,
    fontWeight: '600',
  },
  chipRow: {
    marginBottom: 8,
  },
  chip: {
    backgroundColor: '#334155',
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: 999,
    marginRight: 6,
  },
  chipActive: {
    backgroundColor: '#38bdf8',
  },
  chipText: {
    color: '#e2e8f0',
    fontSize: 12,
  },
  chipTextActive: {
    color: '#0f172a',
    fontWeight: '700',
  },
  codeInput: {
    backgroundColor: '#0f172a',
    color: '#f8fafc',
    borderRadius: 8,
    paddingHorizontal: 10,
    paddingVertical: 6,
    fontSize: 12,
    marginBottom: 8,
  },
  textBox: {
    backgroundColor: '#0f172a',
    color: '#f8fafc',
    borderRadius: 10,
    padding: 12,
    minHeight: 115,
    fontSize: 15,
    textAlignVertical: 'top',
  },
  swapBtn: {
    alignSelf: 'center',
    backgroundColor: '#334155',
    paddingHorizontal: 16,
    paddingVertical: 10,
    borderRadius: 999,
    marginVertical: 12,
  },
  swapBtnText: {
    color: '#f8fafc',
    fontSize: 13,
    fontWeight: '600',
  },
});

AppRegistry.registerComponent('App', () => App);
