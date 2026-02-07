import { useAppTheme } from '@/contexts/theme-context';
import { Ionicons } from '@expo/vector-icons';
import React, { useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

interface LoginFormProps {
    username: string;
    password: string;
    saveCredentials: boolean;
    loading: boolean;
    onUsernameChange: (value: string) => void;
    onPasswordChange: (value: string) => void;
    onSaveCredentialsChange: (value: boolean) => void;
    onLogin: () => void;
}

export function LoginForm({
    username,
    password,
    saveCredentials,
    loading,
    onUsernameChange,
    onPasswordChange,
    onSaveCredentialsChange,
    onLogin,
}: LoginFormProps) {
    const { colors } = useAppTheme();
    const styles = createStyles(colors);
    const [showPassword, setShowPassword] = useState(false);

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.loginContainer}>
                <Text style={styles.pageTitle}>WebUntis Login</Text>
                <TextInput
                    style={styles.input}
                    placeholder="Username"
                    value={username}
                    onChangeText={onUsernameChange}
                    autoCapitalize="none"
                    placeholderTextColor={colors.textSecondary}
                />
                <View style={styles.passwordContainer}>
                    <TextInput
                        style={[styles.input, styles.passwordInput]}
                        placeholder="Password"
                        value={password}
                        onChangeText={onPasswordChange}
                        secureTextEntry={!showPassword}
                        placeholderTextColor={colors.textSecondary}
                    />
                    <Pressable
                        style={styles.toggleButton}
                        onPress={() => setShowPassword((s) => !s)}
                        accessibilityLabel={showPassword ? 'Hide password' : 'Show password'}
                    >
                        <Ionicons name={showPassword ? 'eye-off' : 'eye'} size={20} color={colors.primary} />
                    </Pressable>
                </View>
                <Pressable
                    style={styles.checkboxContainer}
                    onPress={() => onSaveCredentialsChange(!saveCredentials)}
                >
                    <View style={[styles.checkbox, saveCredentials && styles.checkboxChecked]}>
                        {saveCredentials && <Text style={styles.checkmark}>✓</Text>}
                    </View>
                    <Text style={styles.checkboxLabel}>Save credentials</Text>
                </Pressable>
                <Pressable
                    style={[styles.primaryButton, loading && styles.primaryButtonDisabled]}
                    onPress={onLogin}
                    disabled={loading}
                >
                    {loading ? (
                        <ActivityIndicator color="#fff" />
                    ) : (
                        <Text style={styles.primaryButtonText}>Login</Text>
                    )}
                </Pressable>
            </View>
        </SafeAreaView>
    );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>['colors']) =>
    StyleSheet.create({
        container: {
            flex: 1,
            backgroundColor: colors.background,
        },
        loginContainer: {
            padding: 20,
            flex: 1,
            justifyContent: 'center',
        },
        pageTitle: {
            fontSize: 32,
            fontWeight: 'bold',
            color: colors.text,
            marginBottom: 24,
        },
        input: {
            height: 48,
            borderColor: colors.border,
            borderWidth: 1,
            marginBottom: 12,
            paddingHorizontal: 12,
            borderRadius: 8,
            color: colors.text,
            backgroundColor: colors.surface,
            fontSize: 16,
        },
        checkboxContainer: {
            flexDirection: 'row',
            alignItems: 'center',
            marginBottom: 20,
        },
        checkbox: {
            width: 24,
            height: 24,
            borderWidth: 2,
            borderColor: colors.primary,
            borderRadius: 6,
            marginRight: 12,
            justifyContent: 'center',
            alignItems: 'center',
        },
        checkboxChecked: {
            backgroundColor: colors.primary,
        },
        checkmark: {
            color: '#fff',
            fontSize: 16,
            fontWeight: 'bold',
        },
        checkboxLabel: {
            fontSize: 16,
            color: colors.text,
        },
        primaryButton: {
            backgroundColor: colors.primary,
            paddingVertical: 14,
            paddingHorizontal: 20,
            borderRadius: 8,
            alignItems: 'center',
            justifyContent: 'center',
        },
        primaryButtonDisabled: {
            opacity: 0.6,
        },
        primaryButtonText: {
            color: '#fff',
            fontSize: 16,
            fontWeight: '600',
        },
        passwordContainer: {
            position: 'relative',
            marginBottom: 12,
        },
        passwordInput: {
            paddingRight: 80,
        },
        toggleButton: {
            position: 'absolute',
            right: 10,
            top: 14,
            height: 20,
            justifyContent: 'center',
            alignItems: 'center',
            paddingHorizontal: 8,
        },
        toggleText: {
            color: colors.primary,
            fontWeight: '600',
        },
    });
