import { useAppTheme } from '@/contexts/theme-context';
import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

export type ActiveView = 'stundenplan' | 'raumsuche';

interface ViewSwitchProps {
    activeView: ActiveView;
    onViewChange: (view: ActiveView) => void;
}

export function ViewSwitch({ activeView, onViewChange }: ViewSwitchProps) {
    const { colors } = useAppTheme();
    const styles = createStyles(colors);

    return (
        <View style={styles.switchRow}>
            <Pressable
                onPress={() => onViewChange('stundenplan')}
                style={({ pressed }) => [
                    styles.switchButton,
                    activeView === 'stundenplan' && styles.switchButtonActive,
                    pressed && styles.switchButtonPressed,
                ]}
            >
                <Text
                    style={[
                        styles.switchText,
                        activeView === 'stundenplan' && styles.switchTextActive,
                    ]}
                >
                    Stundenplan
                </Text>
            </Pressable>
            <Pressable
                onPress={() => onViewChange('raumsuche')}
                style={({ pressed }) => [
                    styles.switchButton,
                    activeView === 'raumsuche' && styles.switchButtonActive,
                    pressed && styles.switchButtonPressed,
                ]}
            >
                <Text
                    style={[
                        styles.switchText,
                        activeView === 'raumsuche' && styles.switchTextActive,
                    ]}
                >
                    Raumsuche
                </Text>
            </Pressable>
        </View>
    );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>['colors']) =>
    StyleSheet.create({
        switchRow: {
            flexDirection: 'row',
            padding: 8,
            backgroundColor: colors.headerBackground,
        },
        switchButton: {
            flex: 1,
            paddingVertical: 10,
            marginHorizontal: 6,
            borderRadius: 8,
            backgroundColor: colors.surface,
            alignItems: 'center',
            justifyContent: 'center',
        },
        switchButtonActive: {
            backgroundColor: colors.primary,
        },
        switchButtonPressed: {
            opacity: 0.9,
        },
        switchText: {
            color: colors.text,
            fontWeight: '600',
        },
        switchTextActive: {
            color: '#fff',
        },
    });
