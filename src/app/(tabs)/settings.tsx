import { hasStoredCredentials, useWebUntisAuth } from '@/contexts/auth-context';
import { PRIMARY_COLORS, useAppTheme } from '@/contexts/theme-context';
import React, { useEffect, useState } from 'react';
import {
  Alert,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

export default function SettingsScreen() {
  const { primaryColor, setPrimaryColor, colors, colorScheme } = useAppTheme();
  const { deleteAllData } = useWebUntisAuth();
  const [hasWebUntisData, setHasWebUntisData] = useState(false);
  const [username, setUsername] = useState<string | null>(null);

  useEffect(() => {
    checkWebUntisData();
  }, []);

  const checkWebUntisData = async () => {
    const { hasCredentials, username: name } = await hasStoredCredentials();
    setHasWebUntisData(hasCredentials);
    setUsername(name);
  };

  const handleDeleteWebUntisData = () => {
    Alert.alert(
      'Delete WebUntis Data',
      'This will delete your saved login credentials and course selection. You will need to login again.',
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: async () => {
            try {
              await deleteAllData();
              setHasWebUntisData(false);
              setUsername(null);
              Alert.alert('Success', 'WebUntis data has been deleted. Please login again in the WebUntis tab.');
            } catch (e) {
              Alert.alert('Error', 'Failed to delete WebUntis data.');
            }
          },
        },
      ]
    );
  };

  const styles = createStyles(colors, colorScheme);

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.pageTitle}>Settings</Text>

        {/* Primary Color Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Primary Color</Text>
          <Text style={styles.sectionDescription}>
            Choose a primary color for the app
          </Text>
          <View style={styles.colorGrid}>
            {PRIMARY_COLORS.map((color) => (
              <Pressable
                key={color.value}
                style={[
                  styles.colorOption,
                  { backgroundColor: color.value },
                  primaryColor === color.value && styles.colorOptionSelected,
                ]}
                onPress={() => setPrimaryColor(color.value)}
              >
                {primaryColor === color.value && (
                  <Text style={styles.checkmark}>✓</Text>
                )}
              </Pressable>
            ))}
          </View>
        </View>

        {/* WebUntis Data Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>WebUntis Data</Text>
          {hasWebUntisData ? (
            <>
              <Text style={styles.sectionDescription}>
                Login credentials are saved{username ? ` for user ${username}` : ''}
              </Text>
              <Pressable
                style={[styles.dangerButton, { borderColor: colors.error }]}
                onPress={handleDeleteWebUntisData}
              >
                <Text style={[styles.dangerButtonText, { color: colors.error }]}>
                  Delete WebUntis Login Data
                </Text>
              </Pressable>
            </>
          ) : (
            <Text style={styles.sectionDescription}>
              No saved login data. Login in the WebUntis tab to save your credentials.
            </Text>
          )}
        </View>

        {/* About Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>About</Text>
          <Text style={styles.sectionDescription}>
            OTH App - Your companion for university life
          </Text>
          <Text style={styles.versionText}>Version 1.0.0</Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>['colors'], colorScheme: 'light' | 'dark') =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    content: {
      padding: 20,
    },
    pageTitle: {
      fontSize: 32,
      fontWeight: 'bold',
      color: colors.text,
      marginBottom: 24,
    },
    section: {
      marginBottom: 32,
      backgroundColor: colors.cardBackground,
      padding: 16,
      borderRadius: 12,
      borderWidth: colorScheme === 'light' ? 1 : 0,
      borderColor: colors.border,
    },
    sectionTitle: {
      fontSize: 18,
      fontWeight: '600',
      color: colors.text,
      marginBottom: 8,
    },
    sectionDescription: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    colorGrid: {
      flexDirection: 'row',
      flexWrap: 'wrap',
      gap: 12,
    },
    colorOption: {
      width: 48,
      height: 48,
      borderRadius: 24,
      justifyContent: 'center',
      alignItems: 'center',
    },
    colorOptionSelected: {
      borderWidth: 3,
      borderColor: colorScheme === 'dark' ? '#FFFFFF' : '#000000',
    },
    checkmark: {
      color: '#FFFFFF',
      fontSize: 20,
      fontWeight: 'bold',
      textShadowColor: 'rgba(0, 0, 0, 0.5)',
      textShadowOffset: { width: 1, height: 1 },
      textShadowRadius: 2,
    },
    dangerButton: {
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderRadius: 8,
      borderWidth: 1,
      alignItems: 'center',
    },
    dangerButtonText: {
      fontSize: 16,
      fontWeight: '600',
    },
    versionText: {
      fontSize: 14,
      color: colors.textSecondary,
    },
  });
